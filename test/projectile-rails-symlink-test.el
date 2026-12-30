(defmacro projectile-rails-test-with-linked-app (files &rest body)
  "Evaluate BODY in a symbolic link to a new Rails application that has FILES."
  (declare (indent 1))
  `(projectile-rails-test-with-app ,files
     (let ((link (make-temp-name (concat temporary-file-directory "projectile-rails-link")))
           (buffers (buffer-list)))
       (make-symbolic-link (directory-file-name default-directory) link)
       (unwind-protect
           (let ((default-directory (file-name-as-directory link)))
             (save-window-excursion ,@body))
         (--each (-difference (buffer-list) buffers)
           (with-current-buffer it (set-buffer-modified-p nil))
           (kill-buffer it))
         (delete-file link)))))

(expectations
 (desc "extracting a region in an application opened through a symbolic link"
       (expect "<%= render 'users/user' %>\n"
               (projectile-rails-test-with-linked-app '("app/views/users/show.html.erb")
                 (let ((view (find-file "app/views/users/show.html.erb")))
                   (insert "<b>Name</b>\n")
                   (set-mark (point-min))
                   (cl-letf (((symbol-function 'read-file-name) (lambda (&rest _) (expand-file-name "_user.html.erb"))))
                     (call-interactively #'projectile-rails-extract-region))
                   (with-current-buffer view (buffer-string))))))
 (desc "going to a constant in an application opened through a symbolic link"
       (expect '("user.rb")
               (projectile-rails-test-with-linked-app '("app/models/comment.rb" "app/models/user.rb")
                 (find-file "app/models/comment.rb")
                 (mapcar #'file-name-nondirectory (projectile-rails--constant-files "User"))))))
