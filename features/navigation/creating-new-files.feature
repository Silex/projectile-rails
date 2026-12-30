Feature: Creating new files

Scenario: Creating a new model
  Given file "app/models/user.rb" exists
  And I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-model" selecting "foo" and confirm
  Then I am in file "app/models/foo.rb"

Scenario: Creating a new controller
  Given file "app/models/user.rb" exists
  And I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-controller" selecting "foos" and confirm
  Then I am in file "app/controllers/foos_controller.rb"

Scenario: Creating a new template
  Given file "app/models/user.rb" exists
  And I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-view" selecting "users/foo.html.erb" and confirm
  Then I am in file "app/views/users/foo.html.erb"

Scenario: Creating a new mailer
  Given file "app/models/user.rb" exists
  And I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-mailer" selecting "foo_mailer" and confirm
  Then I am in file "app/mailers/foo_mailer.rb"

Scenario: Creating the first serializer
  Given I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-serializer" selecting "user" and confirm
  Then I am in file "app/serializers/user_serializer.rb"

Scenario: Creating the first serializer of the current resource
  Given I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-serializer" selecting "user" and confirm
  Then I am in file "app/serializers/user_serializer.rb"

Scenario: Creating a new template of the current resource
  Given directory "app/views/cars/" exists
  And directory "app/views/admin/cars/" exists
  And file "app/views/cars/index.html.erb" exists
  And file "app/views/admin/cars/index.html.erb" exists
  And I open the app file "app/models/car.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-view" selecting "new.html.erb" and confirm
  Then I am in file "app/views/cars/new.html.erb"

Scenario: Creating a new template of the current resource in a namespace
  Given directory "app/views/cars/" exists
  And directory "app/views/admin/cars/" exists
  And file "app/views/cars/index.html.erb" exists
  And file "app/views/admin/cars/index.html.erb" exists
  And I open the app file "app/models/car.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-view" selecting "admin/cars/new.html.erb" and confirm
  Then I am in file "app/views/admin/cars/new.html.erb"

Scenario: Creating a new template of a resource that is only in a namespace
  Given directory "app/views/admin/bikes/" exists
  And file "app/views/admin/bikes/index.html.erb" exists
  And file "app/views/admin/bikes/show.html.erb" exists
  And I open the app file "app/models/bike.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-view" selecting "admin/bikes/new.html.erb" and confirm
  Then I am in file "app/views/admin/bikes/new.html.erb"

Scenario: Creating a new controller next to the current ones
  Given file "app/controllers/cars_controller.rb" exists
  And file "app/controllers/admin/cars_controller.rb" exists
  And I open the app file "app/models/car.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-controller" selecting "admin/car_parts" and confirm
  Then I am in file "app/controllers/admin/car_parts_controller.rb"

Scenario: Creating a new model in a namespace that the current ones are not in
  Given directory "app/models/blog/" exists
  And file "app/models/admin/post.rb" exists
  And file "app/models/blog/post.rb" exists
  And I open the app file "app/controllers/posts_controller.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-model" selecting "shop/post" and confirm
  Then I am in file "app/models/shop/post.rb"

Scenario: Creating a new model without a namespace when the current ones have one
  Given directory "app/models/blog/" exists
  And file "app/models/admin/post.rb" exists
  And file "app/models/blog/post.rb" exists
  And I open the app file "app/controllers/posts_controller.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-model" selecting "post" and confirm
  Then I am in file "app/models/post.rb"

Scenario: Creating a new template in a sub-directory of the ones of the current resource
  Given directory "app/views/cars/" exists
  And file "app/views/cars/index.html.erb" exists
  And file "app/views/cars/show.html.erb" exists
  And I open the app file "app/models/car.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-view" selecting "partials/_row.html.erb" and confirm
  Then I am in file "app/views/cars/partials/_row.html.erb"

Scenario: Creating a new stylesheet when the current ones have the same name
  Given file "app/assets/stylesheets/cars.css" exists
  And file "app/assets/stylesheets/cars.css.scss" exists
  And I open the app file "app/models/car.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-stylesheet" selecting "car_parts" and confirm
  Then I am in file "app/assets/stylesheets/car_parts.scss"

Scenario: Creating a new fixture when the current resource has a factory too
  Given directory "test/fixtures/" exists
  And file "test/fixtures/cars.yml" exists
  And directory "test/factories/" exists
  And file "test/factories/cars.rb" exists
  And I open the app file "app/models/car.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-current-fixture" selecting "test/fixtures/wheels" and confirm
  Then I am in file "test/fixtures/wheels.yml"

Scenario: Creating a new locale called de
  Given I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-locale" selecting "de" and confirm
  Then I am in file "config/locales/de.yml"

Scenario: Creating a new locale called devise.de
  Given I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-locale" selecting "devise.de" and confirm
  Then I am in file "config/locales/devise.de.yml"

Scenario: Creating a new locale called fr.rb
  Given I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode
  When I run command "projectile-rails-find-locale" selecting "fr.rb" and confirm
  Then I am in file "config/locales/fr.rb"
