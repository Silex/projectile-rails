(defun projectile-rails-test-server-links (line)
  "Return the (FILE LINE) of each file link made in LINE of the server buffer."
  (with-temp-buffer
    (insert line "\n")
    (projectile-rails--log-buffer-make-buttons (point-min) (point-max))
    (--map (list (button-get it 'file) (button-get it 'line))
           (overlays-in (point-min) (point-max)))))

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

(expectations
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
       (desc "clicking a link"
             (expect '("gems/rack/lib/rack/etag.rb" 2)
                     (projectile-rails-test-click-server-link "gems/rack/lib/rack/etag.rb:2:in 'call'"))
             (expect '("gems/rack/lib/rack/etag.rb" 2)
                     (projectile-rails-test-click-server-link "rack (3.1.8) lib/rack/etag.rb:2:in 'call'"))
             (expect 'user-error
                     (projectile-rails-test-click-server-link "lib/rack/etag.rb:2:in 'call'"))
             (expect 'user-error
                     (projectile-rails-test-click-server-link "rack (3.1.8) lib/rack/gone.rb:2:in 'call'")))))
