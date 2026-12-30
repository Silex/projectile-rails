(defun projectile-rails-test-goto-gem (path)
  "Go to the gem of PATH in an application that only has activesupport and my_gem.
Return the directory that is opened, or the message of the error."
  (cl-letf (((symbol-function 'projectile-rails--gem-path)
             (lambda (gem)
               (if (member gem '("activesupport" "my_gem")) gem (user-error "Could not find gem %s" gem))))
            ((symbol-function 'dired) #'identity))
    (condition-case err
        (projectile-rails-goto-gem path)
      (user-error (cadr err)))))

(expectations
 (desc "projectile-rails-goto-gem"
       (expect '("activesupport" "my_gem" "Could not find gem other_gem")
               (mapcar #'projectile-rails-test-goto-gem '("active_support/core_ext" "my_gem/version" "other_gem")))))
