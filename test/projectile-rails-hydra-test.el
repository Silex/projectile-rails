(defun projectile-rails-test-hydra-after-compiling-without-it ()
  "Compile the package without hydra, load it with hydra and return the output.
This happens in another Emacs, which prints whether the hydra is defined."
  (let* ((dir (file-name-as-directory (make-temp-file "projectile-rails-hydra" t)))
         (source (concat dir "projectile-rails.el"))
         (script (concat dir "script.el")))
    (unwind-protect
        (progn
          (copy-file (expand-file-name "projectile-rails.el" projectile-rails-root-path) source)
          (with-temp-file (concat dir "hydra.el")
            (prin1 '(defmacro defhydra (name &rest _)
                      `(defun ,(intern (format "%s/body" name)) () (interactive)))
                   (current-buffer))
            (prin1 '(provide 'hydra) (current-buffer)))
          (with-temp-file script
            (prin1 `(progn
                      (setq load-path ',load-path)
                      (byte-compile-file ,source)
                      (add-to-list 'load-path ,dir)
                      (load ,(concat source "c") nil t)
                      (princ (if (commandp 'hydra-projectile-rails/body) "defined" "missing")))
                   (current-buffer)))
          (with-temp-buffer
            (call-process (expand-file-name invocation-name invocation-directory)
                          nil '(t nil) nil "-Q" "--batch" "-l" script)
            (buffer-string)))
      (delete-directory dir t))))

(expectations
 (desc "hydra-projectile-rails"
       (expect "defined"
               (projectile-rails-test-hydra-after-compiling-without-it))))
