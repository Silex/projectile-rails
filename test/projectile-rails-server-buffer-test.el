(defun projectile-rails-test-server-links (line)
  "Return the (FILE LINE) of each file link made in LINE of the server buffer."
  (with-temp-buffer
    (insert line "\n")
    (projectile-rails--log-buffer-make-buttons (point-min) (point-max))
    (--map (list (button-get it 'file) (button-get it 'line))
           (overlays-in (point-min) (point-max)))))

(defun projectile-rails-test-server-labels (line)
  "Return the text of each link made in LINE of the server buffer."
  (with-temp-buffer
    (insert line "\n")
    (projectile-rails--log-buffer-make-buttons (point-min) (point-max))
    (mapcar #'button-label (overlays-in (point-min) (point-max)))))

(defun projectile-rails-test-click-server-link (line)
  "Click the link in LINE of the server buffer.
Return the visited file, relative to a directory where only the file
gems/rack/lib/rack/etag.rb exists, and the line number, or the error."
  (let* ((dir (file-name-as-directory (file-truename (make-temp-file "projectile-rails-server" t))))
         (file (concat dir "gems/rack/lib/rack/etag.rb")))
    (unwind-protect
        (with-temp-buffer
          (setq default-directory dir)
          (make-directory (file-name-directory file) t)
          (write-region "1\n2\n3\n" nil file nil 'silent)
          (insert line "\n")
          (projectile-rails--log-buffer-make-buttons (point-min) (point-max))
          (save-window-excursion
            (condition-case err
                (with-mock
                 (stub projectile-rails--gem-path => (concat dir "gems/rack/"))
                 (push-button (overlay-start (car (overlays-in (point-min) (point-max)))))
                 (prog1 (list (file-relative-name buffer-file-name dir) (line-number-at-pos))
                   (kill-buffer)))
              (user-error (car err)))))
      (delete-directory dir t))))

(defun projectile-rails-test-visited-from-log (directory line)
  "Return the file that the link in LINE of the server buffer visits.
The server runs in DIRECTORY, where every file exists."
  (with-temp-buffer
    (setq default-directory directory)
    (insert line "\n")
    (projectile-rails--log-buffer-make-buttons (point-min) (point-max))
    (cl-letf* ((visited nil)
               ((symbol-function 'projectile-rails-root) (lambda () directory))
               ((symbol-function 'file-exists-p) #'always)
               ((symbol-function 'find-file) (lambda (path &rest _) (setq visited path))))
      (push-button (overlay-start (car (overlays-in (point-min) (point-max)))))
      visited)))

(defun projectile-rails-test-server-buffers ()
  "Return the server buffers."
  (--filter (with-current-buffer it (derived-mode-p 'projectile-rails-server-mode)) (buffer-list)))

(defun projectile-rails-test-run-servers (&rest names)
  "Run the server of each application in NAMES, in order.
Return the names of the buffers it showed, then the status of the servers
that are left after killing the first buffer."
  (let* ((dir (file-name-as-directory (file-truename (make-temp-file "projectile-rails-servers" t))))
         (projectile-rails-custom-server-command (or projectile-rails-custom-server-command "sleep 30"))
         (kill-buffer-query-functions nil)
         buffers)
    (unwind-protect
        (progn
          (dolist (name names)
            (let ((default-directory (concat dir name "/")))
              (make-directory (concat default-directory "config") t)
              (write-region "" nil "Gemfile" nil 'silent)
              (write-region "" nil "config/environment.rb" nil 'silent)
              (with-temp-buffer
                (save-window-excursion
                  (projectile-rails-server)
                  (push (--first (file-equal-p (buffer-local-value 'compilation-directory it) (concat dir name))
                                 (projectile-rails-test-server-buffers))
                        buffers)))))
          (let ((shown (mapcar #'buffer-name (reverse buffers))))
            (kill-buffer (car (last buffers)))
            (list shown (--map (process-status (get-buffer-process it)) (projectile-rails-test-server-buffers)))))
      (mapc #'kill-buffer (projectile-rails-test-server-buffers))
      (delete-directory dir t))))

(defun projectile-rails-test-restart-server ()
  "Run a server that stops at once, then run it again.
Return the name and the status of each server that is left."
  (let ((default-directory (file-name-as-directory (file-truename (make-temp-file "projectile-rails-server" t))))
        (kill-buffer-query-functions nil))
    (unwind-protect
        (save-window-excursion
          (make-directory "config")
          (write-region "" nil "Gemfile" nil 'silent)
          (write-region "" nil "config/environment.rb" nil 'silent)
          (let ((projectile-rails-custom-server-command "exit 1"))
            (projectile-rails-server))
          (with-timeout (5 (error "The server did not stop"))
            (while (get-buffer-process (car (projectile-rails-test-server-buffers)))
              (accept-process-output nil 0.1)))
          (let ((projectile-rails-custom-server-command "sleep 30"))
            (projectile-rails-server))
          (--map (list (buffer-name it) (and (get-buffer-process it) (process-status (get-buffer-process it))))
                 (projectile-rails-test-server-buffers)))
      (mapc #'kill-buffer (projectile-rails-test-server-buffers))
      (delete-directory default-directory t))))

(defun projectile-rails-test-links-of-chunks (&rest chunks)
  "Return the text of the links of a server that prints CHUNKS one at a time."
  (with-temp-buffer
    (with-mock
     (stub projectile-rails-mode)
     (projectile-rails-server-mode))
    (let ((process (start-process "server" (current-buffer) "sleep" "30")))
      (set-process-query-on-exit-flag process nil)
      (unwind-protect
          (progn
            (--each chunks (compilation-filter process it))
            (mapcar #'button-label (--filter (overlay-get it 'button) (overlays-in (point-min) (point-max)))))
        (delete-process process)))))

(defun projectile-rails-test-full-server-buffer ()
  "Return the lines and the number of links of a server buffer of 5 lines.
The server prints more lines than that, one at a time."
  (with-temp-buffer
    (let ((projectile-rails-compilation-buffer-maximum-size 5))
      (with-mock
       (stub projectile-rails-mode)
       (projectile-rails-server-mode)))
    (let ((inhibit-read-only t)
          (process (start-process "server" (current-buffer) "sleep" "30")))
      (set-process-query-on-exit-flag process nil)
      (unwind-protect
          (progn
            (dotimes (i 20)
              (compilation-filter process (format "app/models/user.rb:%d:in 'name'\n" i)))
            (list (count-lines (point-min) (point-max))
                  (length (--filter (overlay-get it 'button) (overlays-in (point-min) (point-max))))))
        (delete-process process)))))

(expectations
 (desc "server buffers"
       (expect '(("*projectile-rails-server*" "*projectile-rails-server*") nil)
               (projectile-rails-test-run-servers "shop" "shop"))
       (expect '(("*projectile-rails-server*" "*projectile-rails-server*<2>") (run))
               (projectile-rails-test-run-servers "shop" "blog"))
       (desc "after the server stopped"
             (expect '(("*projectile-rails-server*" run))
                     (projectile-rails-test-restart-server)))
       (desc "with a command that changes the directory"
             (expect '(("*projectile-rails-server*" "*projectile-rails-server*") nil)
                     (let ((projectile-rails-custom-server-command "cd / && sleep 30"))
                       (projectile-rails-test-run-servers "shop" "shop")))))
 (desc "a server buffer that has reached its maximum size"
       (expect '(5 5)
               (projectile-rails-test-full-server-buffer)))
 (desc "output that arrives in several pieces"
       (expect '("app/models/user.rb:12")
               (projectile-rails-test-links-of-chunks "app/models/us" "er.rb:12:in 'name'\n"))
       (expect '("users/_user.html.erb")
               (projectile-rails-test-links-of-chunks "  Rendered users/_us" "er.html.erb" " (Duration: 1.6ms)\n"))
       (expect '("app/models/user.rb:12")
               (projectile-rails-test-links-of-chunks "app/models/user.rb:12:in 'name'" " (again)\n"))
       (desc "after a long line"
             (expect '(("app/models/user.rb:12") ("app/models/user.rb:12") ("app/models/user.rb:12"))
                     (--map (projectile-rails-test-links-of-chunks (concat "from app/models/user.rb:12:" (make-string it ?x)) " (again)\n")
                            '(900 990 1100)))))
 (desc "output without a newline that is before a text of the user"
       (expect 1
               (with-temp-buffer
                 (insert "app/models/user.rb:12: ")
                 (let ((end (point)))
                   (insert "typed")
                   (projectile-rails--log-buffer-make-buttons (point-min) end)
                   (length (overlays-in (point-min) (point-max)))))))
 (desc "template links in the server buffer"
       (expect '("users/_user.html.erb")
               (projectile-rails-test-server-labels "  Rendered users/_user.html.erb (Duration: 1.6ms)"))
       (expect '("layouts/application.html.erb")
               (projectile-rails-test-server-labels "  Rendered layout layouts/application.html.erb (Duration: 1.6ms)"))
       (expect '("users/_user.html.erb")
               (projectile-rails-test-server-labels "  Rendered collection of users/_user.html.erb [3 times] (Duration: 1.6ms)"))
       (expect nil
               (projectile-rails-test-server-labels "  Rendered collection of templates (Duration: 1.6ms)"))
       (expect nil
               (projectile-rails-test-server-labels "  Rendered inline template (Duration: 1.6ms)")))
 (desc "clicking a template link in the server buffer"
       (expect "/shop/app/views/users/_user.html.erb"
               (projectile-rails-test-visited-from-log "/shop/" "  Rendered users/_user.html.erb (Duration: 1.6ms)"))
       (expect "/shop/app/views/users/_userCard.html.erb"
               (projectile-rails-test-visited-from-log "/shop/" "  Rendered users/_userCard.html.erb (Duration: 1.6ms)"))
       (expect "/shop/packs/cart/app/views/carts/show.html.erb"
               (projectile-rails-test-visited-from-log "/shop/" "  Rendered packs/cart/app/views/carts/show.html.erb (Duration: 1.6ms)"))
       (expect "/gems/devise-4.9.4/app/views/devise/sessions/new.html.erb"
               (projectile-rails-test-visited-from-log "/shop/" "  Rendered /gems/devise-4.9.4/app/views/devise/sessions/new.html.erb (Duration: 1.6ms)"))
       (expect "/ssh:web:/gems/devise-4.9.4/app/views/devise/sessions/new.html.erb"
               (projectile-rails-test-visited-from-log "/ssh:web:/shop/" "  Rendered /gems/devise-4.9.4/app/views/devise/sessions/new.html.erb (Duration: 1.6ms)")))
 (desc "file links in the server buffer"
       (expect '(("app/models/user.rb" "12"))
               (projectile-rails-test-server-links "app/models/user.rb:12:in `foo'"))
       (expect '(("app/views/users/index.html.erb" "3"))
               (projectile-rails-test-server-links "\033[0mapp/views/users/index.html.erb:3:in `foo'"))
       (desc "timestamps"
             (expect nil
                     (projectile-rails-test-server-links "Started GET \"/\" for 127.0.0.1 at 2026-12-30 12:34:56 +0100"))
             (expect '(("app/models/user.rb" "12"))
                     (projectile-rails-test-server-links "E, [2026-12-30T12:34:56.123456 #1] ERROR -- : app/models/user.rb:12:in `foo'")))
       (desc "start of the path"
             (expect '(("/home/me/.rvm/gems/ruby-3.4.1@shop/gems/rack-3.1.8/lib/rack/etag.rb" "29"))
                     (projectile-rails-test-server-links "/home/me/.rvm/gems/ruby-3.4.1@shop/gems/rack-3.1.8/lib/rack/etag.rb:29:in 'call'"))
             (expect '(("/home/me/c++/app/models/user.rb" "12"))
                     (projectile-rails-test-server-links "  from (/home/me/c++/app/models/user.rb:12:in 'name')"))
             (expect '(("c:/shop/app/models/user.rb" "12"))
                     (projectile-rails-test-server-links "c:/shop/app/models/user.rb:12:in 'name'")))
       (desc "clicking a link of an application on another host"
             (expect "/ssh:web:/shop/app/models/user.rb"
                     (projectile-rails-test-visited-from-log "/ssh:web:/shop/" "/shop/app/models/user.rb:1:in 'name'"))
             (expect "/ssh:web:/shop/app/models/user.rb"
                     (projectile-rails-test-visited-from-log "/ssh:web:/shop/" "app/models/user.rb:1:in 'name'")))
       (desc "clicking a link"
             (expect '("gems/rack/lib/rack/etag.rb" 2)
                     (projectile-rails-test-click-server-link "gems/rack/lib/rack/etag.rb:2:in 'call'"))
             (expect '("gems/rack/lib/rack/etag.rb" 2)
                     (projectile-rails-test-click-server-link "rack (3.1.8) lib/rack/etag.rb:2:in 'call'"))
             (expect 'user-error
                     (projectile-rails-test-click-server-link "lib/rack/etag.rb:2:in 'call'"))
             (expect 'user-error
                     (projectile-rails-test-click-server-link "rack (3.1.8) lib/rack/gone.rb:2:in 'call'")))))
