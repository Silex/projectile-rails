(let ((current-directory (file-name-directory load-file-name)))
  (setq projectile-rails-test-path (expand-file-name "." current-directory))
  (setq projectile-rails-root-path (expand-file-name ".." current-directory)))

(add-to-list 'load-path projectile-rails-root-path)
(add-to-list 'load-path projectile-rails-test-path)

(require 'projectile-rails)
(require 'ert-expectations)

(defmacro projectile-rails-test-with-app (files &rest body)
  "Evaluate BODY in a new Rails application that has FILES, which are empty.
`default-directory' is its root."
  (declare (indent 1))
  `(let ((default-directory (file-name-as-directory (file-truename (make-temp-file "projectile-rails-app" t))))
         (projectile-indexing-method 'native)
         (projectile-enable-caching nil))
     (unwind-protect
         (progn
           (dolist (file (append '("Gemfile" "config/environment.rb") ,files))
             (make-directory (file-name-directory (expand-file-name file)) t)
             (write-region "" nil file nil 'silent))
           ,@body)
       (delete-directory default-directory t))))

(dolist (test-file (or argv (directory-files projectile-rails-test-path t "-test.el$")))
  (load test-file nil t))

(ert-run-tests-batch-and-exit t)
