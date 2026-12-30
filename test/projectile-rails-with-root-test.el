(expectations
 (desc "the commands that run Rails, outside a Rails application"
       (expect '("Not in a Rails application" "Not in a Rails application" "Not in a Rails application" "Not in a Rails application")
               (with-mock
                (stub projectile-rails-root => nil)
                (--map (condition-case err
                           (call-interactively it)
                         (error (error-message-string err)))
                       '(projectile-rails-console projectile-rails-dbconsole projectile-rails-generate projectile-rails-destroy))))))
