(expectations
 (desc "projectile-rails-find-log"
       (expect '(user-error "No log directory found")
               (with-mock
                (stub projectile-rails--file-exists-p => nil)
                (condition-case err
                    (projectile-rails-find-log)
                  (error err))))))
