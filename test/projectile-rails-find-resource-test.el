(defun projectile-rails-test-finders ()
  "Return the commands that find a file with a prompt of this package."
  (let (finders)
    (mapatoms (lambda (symbol)
                (let ((name (symbol-name symbol)))
                  (when (and (commandp symbol)
                             (string-prefix-p "projectile-rails-find-" name)
                             (not (string-prefix-p "projectile-rails-find-current-" name))
                             ;; The rake package has its own prompt
                             (not (eq symbol 'projectile-rails-find-rake-task)))
                    (push symbol finders)))))
    finders))

(defun projectile-rails-test-answer-nothing (finder)
  "Run FINDER with an empty answer.
Return the message of its error, or the path that it opens."
  (cl-letf (((symbol-function 'projectile-completing-read)
             (lambda (_prompt _choices &rest args)
               (funcall (or (plist-get args :action) #'identity) "")))
            ((symbol-function 'find-file)
             (lambda (path &rest _) (error "Opened %s" path)))
            ((symbol-function 'projectile-rails-goto-file)
             (lambda (path &rest _) (error "Opened %s" path))))
    (with-mock
     (stub projectile-rails-root => "/shop/")
     (stub projectile-rails--file-exists-p => t)
     (stub projectile-rails-list-entries => '("development.log"))
     (stub projectile-rails-dir-files => nil)
     (condition-case err
         (progn (funcall finder) "Nothing")
       (error (error-message-string err))))))

(expectations
 (desc "an empty answer to a finder"
       (expect nil
               (--remove (equal (cadr it) "No file chosen")
                         (--map (list it (projectile-rails-test-answer-nothing it))
                                (projectile-rails-test-finders))))))
