(require 'sql)

(defun projectile-rails-test-sql-product (config)
  "Return the SQL product of the development environment in CONFIG.
CONFIG is the content of config/database.yml. Return the message when
there is an error."
  (let ((default-directory (file-name-as-directory (make-temp-file "projectile-rails-db" t))))
    (unwind-protect
        (with-mock
         (stub projectile-rails-root => default-directory)
         (make-directory "config")
         (write-region config nil "config/database.yml" nil 'silent)
         (condition-case err
             (projectile-rails--determine-sql-product "development")
           (user-error (cadr err))))
      (delete-directory default-directory t))))

(defun projectile-rails-test-dbconsoles (custom-command &rest consoles)
  "Run dbconsole with CUSTOM-COMMAND for each (APPLICATION ENV) of CONSOLES.
Return the command that the buffer shown each time runs. The bin/rails of
each application prints its command, then keeps running."
  (let ((dir (file-truename (make-temp-file "projectile-rails-dbconsoles" t)))
        (projectile-rails-custom-dbconsole-command custom-command)
        (kill-buffer-query-functions nil)
        (sql-login-delay 0)
        (buffers (buffer-list)))
    (unwind-protect
        (--map
         (let* ((root (format "%s/%s/" dir (car it)))
                (rails (concat root "bin/rails")))
           (unless (file-exists-p rails)
             (make-directory (file-name-directory rails) t)
             (write-region "#!/bin/sh\necho \"$0 $*\"\nexec sleep 30\n" nil rails nil 'silent)
             (set-file-modes rails #o755))
           (with-mock
            (stub projectile-rails-root => root)
            (stub projectile-rails--choose-env => (cadr it))
            (stub projectile-rails--sql-product => 'postgres)
            (save-window-excursion
              (projectile-rails-dbconsole)
              (with-current-buffer (window-buffer)
                (with-timeout (5 (error "No output in %s" (buffer-name)))
                  (while (= (count-lines (point-min) (point-max)) 0)
                    (accept-process-output nil 0.1)))
                (s-chop-prefix (concat dir "/") (s-trim (buffer-string)))))))
         consoles)
      (mapc #'kill-buffer (-difference (buffer-list) buffers))
      (delete-directory dir t))))

(defun projectile-rails-test-program-after-failed-dbconsole ()
  "Run dbconsole with a program that does not exist.
Return its error, and the PostgreSQL program that is set after it."
  (let ((projectile-rails-custom-dbconsole-command "missing-rails dbconsole")
        (sql-postgres-program "psql"))
    (with-mock
     (stub projectile-rails-root => temporary-file-directory)
     (stub projectile-rails--choose-env => "development")
     (stub projectile-rails--sql-product => 'postgres)
     (list (condition-case err
               (projectile-rails-dbconsole)
             (error (and (string-match-p "missing-rails" (error-message-string err)) 'missing-program)))
           sql-postgres-program))))

(expectations
 (desc "projectile-rails--determine-sql-product"
       (desc "the file that rails new creates"
             (expect 'sqlite
                     (projectile-rails-test-sql-product "default: &default
  adapter: sqlite3
  max_connections: <%= ENV.fetch(\"RAILS_MAX_THREADS\") { 5 } %>

development:
  <<: *default
  database: storage/development.sqlite3
")))
       (expect 'mysql
               (projectile-rails-test-sql-product "development:\n  adapter: trilogy\n"))
       (expect 'postgres
               (projectile-rails-test-sql-product "development:\n  adapter: <%= 'postgresql' %>\n"))
       (expect '(postgres ms oracle)
               (--map (projectile-rails-test-sql-product (format "development:\n  adapter: %s\n" it))
                      '("postgis" "sqlserver" "oracle_enhanced")))
       (desc "only a url"
             (expect '(postgres mysql)
                     (--map (projectile-rails-test-sql-product (format "development:\n  url: %s\n" it))
                            '("postgresql://localhost/shop" "mysql2://localhost/shop")))
             (expect 'postgres
                     (projectile-rails-test-sql-product "development:
  primary:
    url: postgres://localhost/shop
  cache:
    adapter: sqlite3
"))
             (expect "No SQL product for the adapter nil of development"
                     (projectile-rails-test-sql-product "development:\n  url: <%= nil %>\n")))
       (desc "code that needs the application"
             (expect 'postgres
                     (projectile-rails-test-sql-product "development:
  adapter: postgresql
production:
  password: <%= Rails.application.credentials.db %>
")))
       (desc "several databases"
             (expect 'postgres
                     (projectile-rails-test-sql-product "development:
  primary:
    adapter: postgresql
  cache:
    adapter: sqlite3
")))
       (desc "no usable adapter"
             (expect "No SQL product for the adapter foo of development"
                     (projectile-rails-test-sql-product "development:\n  adapter: foo\n"))
             (expect "Could not read config/database.yml"
                     (projectile-rails-test-sql-product "development: [\n"))))
 (desc "the SQL product without a local ruby"
       (expect '(mysql "No SQL product ")
               (let ((exec-path nil))
                 (--map (with-mock
                         (stub projectile-completing-read => it)
                         (condition-case err
                             (projectile-rails--sql-product "development")
                           (user-error (cadr err))))
                        '("mysql" "")))))
 (desc "projectile-rails-dbconsole with a custom command"
       (expect '("shop/bin/rails dbconsole -e production")
               (projectile-rails-test-dbconsoles "bin/rails dbconsole" '("shop" "production")))
       (expect '("shop/bin/rails dbconsole [--name=a b] -e test")
               (projectile-rails-test-dbconsoles "bin/rails dbconsole \"[--name=a b]\"" '("shop" "test"))))
 (desc "projectile-rails-dbconsole while other consoles run"
       (expect '("shop/bin/rails dbconsole -e test" "blog/bin/rails dbconsole -e test" "shop/bin/rails dbconsole -e production" "shop/bin/rails dbconsole -e test")
               (projectile-rails-test-dbconsoles "bin/rails dbconsole" '("shop" "test") '("blog" "test") '("shop" "production") '("shop" "test"))))
 (desc "projectile-rails-dbconsole with a program that does not exist"
       (expect '(missing-program "psql")
               (projectile-rails-test-program-after-failed-dbconsole))))
