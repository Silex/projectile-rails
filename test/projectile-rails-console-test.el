(defun projectile-rails-test-console-command (irb-needs-nomultiline)
  "Return the command that the console runs with bin/zeus.
IRB-NEEDS-NOMULTILINE is called to know which arguments IRB needs."
  (let ((projectile-rails-zeus-command "bin/zeus")
        command)
    (with-mock
     (stub projectile-rails-root => temporary-file-directory)
     (stub projectile-rails-spring-p => nil)
     (stub projectile-rails-zeus-p => t)
     (stub projectile-rails-mode)
     (cl-letf (((symbol-function 'inf-ruby--irb-needs-nomultiline-p) irb-needs-nomultiline)
               ((symbol-function 'inf-ruby-console-run) (lambda (cmd _name) (setq command cmd))))
       (projectile-rails-console nil)
       command))))

(expectations
 (desc "projectile-rails-console with zeus"
       (expect "bin/zeus console"
               (projectile-rails-test-console-command #'ignore)))
 (desc "projectile-rails-console without a local irb"
       (expect "bin/zeus console -- --nomultiline --noreadline"
               (projectile-rails-test-console-command (lambda () (error "irb -v exited with status 127"))))))
