(require 'cus-edit)

(defun projectile-rails-test-options-with-wrong-type ()
  "Return the options whose default value does not match their type."
  (let (options)
    (mapatoms (lambda (symbol)
                (when (and (string-prefix-p "projectile-rails-" (symbol-name symbol))
                           (get symbol 'custom-type)
                           (not (get symbol 'byte-obsolete-variable))
                           (not (widget-apply (widget-convert (get symbol 'custom-type))
                                              :match (eval (car (get symbol 'standard-value)) t))))
                  (push symbol options))))
    options))

(expectations
 (desc "options"
       (expect nil
               (projectile-rails-test-options-with-wrong-type))))
