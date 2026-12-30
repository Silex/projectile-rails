Feature: Finding current resource
  In order to go to current resources
  As a user
  I want to be able to find resources connected with the file I'm currently visiting

  Scenario: Finding current model
    Given file "app/models/user.rb" exists
    And I open the app file "app/controllers/users_controller.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-model"
    Then I am in file "app/models/user.rb"

  Scenario: Finding current controller
    Given file "app/controllers/users_controller.rb" exists
    And file "app/controllers/admin/users_controller.rb" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run command "projectile-rails-find-current-controller" selecting "users"
    Then I am in file "app/controllers/users_controller.rb"

  Scenario: Finding current view
    Given file "app/views/users/index.html.erb" exists
    And file "app/views/users/new.html.erb" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run command "projectile-rails-find-current-view" selecting "new.html.erb"
    Then I am in file "app/views/users/new.html.erb"

  Scenario: Finding current helper
    Given file "app/helpers/users_helper.rb" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-helper"
    Then I am in file "app/helpers/users_helper.rb"

  Scenario: Finding current spec
    Given file "spec/controllers/users_controller_spec.rb" exists
    And file "spec/controllers/admin/users_controller_spec.rb" exists
    And I open the app file "app/controllers/users_controller.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-spec"
    Then I am in file "spec/controllers/users_controller_spec.rb"

  Scenario: Finding current migration
    Given file "app/models/user.rb" exists
    And file "db/migrate/12345678901234_create_users.rb" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-migration"
    Then I am in file "db/migrate/12345678901234_create_users.rb"

  Scenario: Finding current model from migration
    Given file "db/migrate/12345678901234_create_users.rb" exists
    And file "app/models/user.rb" exists
    And I open the app file "db/migrate/12345678901234_create_users.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-model"
    Then I am in file "app/models/user.rb"

  Scenario: Finding current model when there is no model for current resource
    Given file "app/models/user.rb" exists
    And I open the app file "app/controllers/foos_controller.rb"
    And I turn on projectile-rails-mode
    When I run command "projectile-rails-find-current-model" selecting "user"
    Then I am in file "app/models/user.rb"

  Scenario: Finding current model next to a model whose name ends the same
    Given file "app/models/user.rb" exists
    And file "app/models/vip_user.rb" exists
    And I open the app file "app/controllers/users_controller.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-model"
    Then I am in file "app/models/user.rb"

  Scenario: Finding current model when a namespace has one too
    Given file "app/models/group.rb" exists
    And file "app/models/admin/group.rb" exists
    And I open the app file "app/controllers/groups_controller.rb"
    And I turn on projectile-rails-mode
    When I run command "projectile-rails-find-current-model" selecting "admin/group"
    Then I am in file "app/models/admin/group.rb"

  Scenario: Finding current controller next to a controller whose name ends the same
    Given file "app/controllers/vip_teams_controller.rb" exists
    And file "app/controllers/teams_controller.rb" exists
    And I open the app file "app/models/team.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-controller"
    Then I am in file "app/controllers/teams_controller.rb"

  Scenario: Finding current view next to views of a resource whose name ends the same
    Given directory "app/views/teams/" exists
    And directory "app/views/vip_teams/" exists
    And file "app/views/teams/index.html.erb" exists
    And file "app/views/vip_teams/index.html.erb" exists
    And I open the app file "app/models/team.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-view"
    Then I am in file "app/views/teams/index.html.erb"

  Scenario: Finding current view when a namespace has one too
    Given file "app/views/users/edit.html.erb" exists
    And file "app/views/admin/users/edit.html.erb" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run command "projectile-rails-find-current-view" selecting "admin/users/edit.html.erb"
    Then I am in file "app/views/admin/users/edit.html.erb"

  Scenario: Finding current migration when there are several
    Given file "db/migrate/12345678901235_create_teams.rb" exists
    And file "db/migrate/12345678901236_add_name_to_teams.rb" exists
    And I open the app file "app/models/team.rb"
    And I turn on projectile-rails-mode
    When I run command "projectile-rails-find-current-migration" selecting "12345678901235_create_teams"
    Then I am in file "db/migrate/12345678901235_create_teams.rb"

  Scenario: Finding current stylesheet
    Given file "app/assets/stylesheets/users.scss" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-stylesheet"
    Then I am in file "app/assets/stylesheets/users.scss"

  Scenario: Finding current javascript
    Given file "app/assets/javascripts/users.coffee" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-javascript"
    Then I am in file "app/assets/javascripts/users.coffee"

  Scenario: Finding current javascript in app/javascript
    Given file "app/javascript/users.js" exists
    And I open the app file "app/models/user.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-javascript"
    Then I am in file "app/javascript/users.js"

  Scenario: Finding current model from app/javascript
    Given file "app/models/user.rb" exists
    And I open the app file "app/javascript/packs/users.js"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-model"
    Then I am in file "app/models/user.rb"

  Scenario: Finding current model when its singular name ends with an s
    Given file "app/models/bonus.rb" exists
    And I open the app file "app/controllers/bonus_controller.rb"
    And I turn on projectile-rails-mode
    When I run "projectile-rails-find-current-model"
    Then I am in file "app/models/bonus.rb"
