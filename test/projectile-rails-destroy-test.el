(expectations
 (desc "the names that projectile-rails-destroy offers"
       (expect '(("assets" "users")
                 ("controller" "admin/users")
                 ("generator" "admin/report")
                 ("helper" "users")
                 ("integration_test" "login")
                 ("job" "cleanup")
                 ("mailer" "user_mailer")
                 ("migration" "create_users")
                 ("model" "user")
                 ("resource" "user")
                 ("scaffold" "user")
                 ("task" "import"))
               (projectile-rails-test-with-app '("app/assets/javascripts/users.js"
                                                 "app/assets/stylesheets/users.css"
                                                 "app/controllers/admin/users_controller.rb"
                                                 "lib/generators/admin/report/report_generator.rb"
                                                 "lib/generators/admin/report/USAGE"
                                                 "app/helpers/users_helper.rb"
                                                 "test/integration/login_test.rb"
                                                 "app/jobs/cleanup_job.rb"
                                                 "app/mailers/user_mailer.rb"
                                                 "db/migrate/20260101000000_create_users.rb"
                                                 "app/models/user.rb"
                                                 "lib/tasks/import.rake")
                 (--map (cl-letf* (((symbol-function 'projectile-rails--destroy-read) (lambda (_) (car it)))
                                   (names nil)
                                   ((symbol-function 'projectile-completing-read) (lambda (_ choices) (setq names choices) "")))
                          (projectile-rails--destroy-with-completion "rails destroy ")
                          (cons (car it) names))
                        projectile-rails-generators)))))
