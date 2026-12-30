(expectations
 (desc "projectile-rails-console with zeus"
       (expect "bin/zeus console"
               (let ((projectile-rails-zeus-command "bin/zeus")
                     command)
                 (with-mock
                  (stub projectile-rails-root => temporary-file-directory)
                  (stub projectile-rails-spring-p => nil)
                  (stub projectile-rails-zeus-p => t)
                  (stub inf-ruby--irb-needs-nomultiline-p => nil)
                  (stub projectile-rails-mode)
                  (cl-letf (((symbol-function 'inf-ruby-console-run) (lambda (cmd _name) (setq command cmd))))
                    (projectile-rails-console nil)
                    command))))))
