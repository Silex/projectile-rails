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

(defun projectile-rails-test-dbconsole-command (custom-command)
  "Return the program and the arguments that dbconsole runs for CUSTOM-COMMAND."
  (let ((projectile-rails-custom-dbconsole-command custom-command)
        command)
    (with-mock
     (stub projectile-rails-root => temporary-file-directory)
     (stub projectile-rails--choose-env => "development")
     (stub projectile-rails--determine-sql-product => 'postgres)
     (cl-letf (((symbol-function 'sql-product-interactive)
                (lambda (product)
                  (funcall (sql-get-product-feature product :sqli-comint-func) product nil)))
               ((symbol-function 'sql-comint)
                (lambda (product arguments &rest _)
                  (setq command (cons (sql-get-product-feature product :sqli-program) arguments)))))
       (projectile-rails-dbconsole)
       command))))

(defun projectile-rails-test-program-after-failed-dbconsole ()
  "Run dbconsole with a program that does not exist.
Return its error, and the PostgreSQL program that is set after it."
  (let ((projectile-rails-custom-dbconsole-command "missing-rails dbconsole")
        (sql-postgres-program "psql"))
    (with-mock
     (stub projectile-rails-root => temporary-file-directory)
     (stub projectile-rails--choose-env => "development")
     (stub projectile-rails--determine-sql-product => 'postgres)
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
 (desc "projectile-rails-dbconsole with a custom command"
       (expect '("bin/rails" "dbconsole")
               (projectile-rails-test-dbconsole-command "bin/rails dbconsole")))
 (desc "projectile-rails-dbconsole with a program that does not exist"
       (expect '(missing-program "psql")
               (projectile-rails-test-program-after-failed-dbconsole))))
