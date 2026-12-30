(expectations
 (desc "an empty answer to the choice of current resources"
       (expect '(user-error "No file chosen")
               (with-mock
                (stub projectile-rails-current-resource-name => "user")
                (stub projectile-rails-choices => #s(hash-table test equal data ("user" "app/models/user.rb" "admin/user" "app/models/admin/user.rb")))
                (stub projectile-completing-read => "")
                (stub projectile-rails-goto-file => 'opened)
                (condition-case err
                    (projectile-rails-find-current-model)
                  (error err))))))
