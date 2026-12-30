(defun projectile-rails-test-destroy (&rest answers)
  "Return the command of projectile-rails-destroy with ANSWERS to its prompts.
Return the message of the error when there is one."
  (projectile-rails-test-with-app '("app/models/user.rb")
    (cl-letf (((symbol-function 'projectile-rails--destroy-read) (lambda (_) (pop answers)))
              ((symbol-function 'projectile-completing-read) (lambda (&rest _) (pop answers))))
      (condition-case err
          (projectile-rails--destroy-with-completion "rails destroy ")
        (user-error (cadr err))))))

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
                        projectile-rails-generators))))
 (desc "the generator that projectile-rails-destroy completes"
       (expect "rails destroy model user"
               (projectile-rails-test-destroy "mo" "user"))
       (expect "rails destroy model user"
               (projectile-rails-test-destroy "model user"))
       (desc "when a whole name starts another one"
             (expect "rails destroy model user"
                     (let ((projectile-rails-generators (cons '("model_concern" (("app/models/" "\\(.+\\)\\.rb$"))) projectile-rails-generators)))
                       (projectile-rails-test-destroy "model" "user"))))
       (desc "with several candidates"
             (expect "rails destroy mailer user_mailer"
                     (projectile-rails-test-destroy "m" "mailer" "user_mailer"))
             (expect "rails destroy model user"
                     (projectile-rails-test-destroy "" "model" "user"))
             (expect "No generator "
                     (projectile-rails-test-destroy "m" "")))))
