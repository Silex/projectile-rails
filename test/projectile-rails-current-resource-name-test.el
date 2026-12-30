(defun projectile-rails-test-resource-names (directory &rest files)
  "Return the resource name of each of FILES, paths in DIRECTORY."
  (--map (with-temp-buffer
           (setq buffer-file-name (concat "/shop/" directory it))
           (prog1 (projectile-rails-current-resource-name)
             (set-visited-file-name nil)))
         files))

(expectations
 (desc "projectile-rails-current-resource-name"
       (desc "non-namespaced model"
             (expect "user"
                     (with-mock
                      (stub buffer-file-name => "/app/models/user.rb")
                      (projectile-rails-current-resource-name))))
       (desc "namespaced model"
             (expect "user"
                     (with-mock
                      (stub buffer-file-name => "/app/models/foo/bar/user.rb")
                      (projectile-rails-current-resource-name)))))
 (desc "non-namespaced controller"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/app/controllers/users_controller.rb")
                (projectile-rails-current-resource-name))))
 (desc "namespaced controller"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/app/controllers/foo/bar/users_controller.rb")
                (projectile-rails-current-resource-name))))
 (desc "non-namespaced template"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/app/views/users/new.html.erb")
                (projectile-rails-current-resource-name))))
 (desc "namespaced template"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/app/views/foo/bar/users/new.html.erb")
                (projectile-rails-current-resource-name))))
 (desc "non-namespaced helper"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/app/helpers/users_helper.rb")
                (projectile-rails-current-resource-name))))
 (desc "namespaced helper"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/app/helpers/foo/bar/users_helper.rb")
                (projectile-rails-current-resource-name))))
 (desc "non-namespaced model spec"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/spec/models/user_spec.rb")
                (projectile-rails-current-resource-name))))
 (desc "namespaced model spec"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/spec/models/foo/bar/user_spec.rb")
                (projectile-rails-current-resource-name))))
 (desc "non-namespaced controller spec"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/spec/controllers/users_controller_spec.rb")
                (projectile-rails-current-resource-name))))
 (desc "namespaced controller spec"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/spec/controllers/foo/bar/users_controller_spec.rb")
                (projectile-rails-current-resource-name))))
 (desc "non-namespaced controller test"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/test/controllers/users_controller_test.rb")
                (projectile-rails-current-resource-name))))
 (desc "namespaced controller test"
       (expect "user"
               (with-mock
                (stub buffer-file-name => "/test/controllers/foo/bar/users_controller_test.rb")
                (projectile-rails-current-resource-name))))
 (desc "assets"
       (expect '("user" "user" "user" "user")
               (projectile-rails-test-resource-names "app/assets/" "stylesheets/users.css" "stylesheets/users.css.scss" "stylesheets/admin/users.scss" "stylesheets/users.sass"))
       (expect '("user" "user" "user" "user")
               (projectile-rails-test-resource-names "app/assets/" "javascripts/users.js" "javascripts/users.js.coffee" "javascripts/admin/users.coffee" "javascripts/users.ts")))
 (desc "specs and tests of the other kinds"
       (expect '("user" "user" "user" "user" "user" "user" "user")
               (projectile-rails-test-resource-names "spec/" "helpers/users_helper_spec.rb" "requests/users_request_spec.rb" "requests/admin/users_spec.rb" "routing/users_routing_spec.rb" "mailers/user_mailer_spec.rb" "serializers/user_serializer_spec.rb" "jobs/user_job_spec.rb"))
       (expect '("user" "user")
               (projectile-rails-test-resource-names "test/" "helpers/users_helper_test.rb" "mailers/user_mailer_test.rb"))
       (desc "a model whose name ends like another kind"
             (expect '("print_job" "service_request")
                     (projectile-rails-test-resource-names "spec/models/" "print_job_spec.rb" "service_request_spec.rb"))))
 (desc "serializers"
       (expect '("user" "user")
               (projectile-rails-test-resource-names "app/serializers/" "user_serializer.rb" "api/v1/user_serializer.rb")))
 (desc "fixtures, factories and fabricators"
       (expect '("user" "user" "user" "user")
               (projectile-rails-test-resource-names "test/" "fixtures/users.yml" "fixtures/admin/users.yml" "factories/admin/users.rb" "fabricators/admin/user_fabricator.rb")))
 (desc "a name with a digit"
       (expect '("oauth2_client")
               (projectile-rails-test-resource-names "spec/" "models/oauth2_client_spec.rb"))
       (expect '("oauth2_client")
               (projectile-rails-test-resource-names "test/" "controllers/oauth2_clients_controller_test.rb"))))
