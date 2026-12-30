Feature: Going to constant at point
  In order to do find fast constants at point
  As a user
  I want to be able to run projectile-rails command and jump to the constant at point

  Background:
    Given I open the app file "app/controllers/foos_controller.rb"
    And I turn on projectile-rails-mode

  Scenario: Going to a model from a ruby symbol in singular form
    And file "app/models/user.rb" exists
    And I clear the buffer and insert:
    """
    belongs_to :user
    """
    And I place the cursor between "belongs_to :u" and "ser"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/models/user.rb"

  Scenario: Going to a model from a ruby symbol in plural form
    And file "app/models/user.rb" exists
    And I clear the buffer and insert:
    """
    belongs_to :users
    """
    And I place the cursor between "belongs_to :u" and "sers"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/models/user.rb"

  Scenario: Going to a lib from a ruby constant in plural form
    And file "lib/admin/memberships.rb" exists
    And I clear the buffer and insert:
    """
    def bar
      Admin::Memberships.object_id
    end
    """
    And I place the cursor between "Admin::M" and "emberships"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "lib/admin/memberships.rb"

  Scenario: Going to a model from a ruby constant
    And file "app/models/user.rb" exists
    And I clear the buffer and insert:
    """
    def bar
      User.count
    end
    """
    And I place the cursor between "Use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/models/user.rb"

  Scenario: Going to a model from a namespaced ruby constant
    And file "app/models/admin/user.rb" exists
    And I clear the buffer and insert:
    """
    def bar
      Admin::User.count
    end
    """
    And I place the cursor between "Use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/models/admin/user.rb"

  Scenario: Going to a lib from a namespaced ruby constant
    And file "lib/admin/logging.rb" exists
    And I clear the buffer and insert:
    """
    def bar
      Admin::Logging.object_id
    end
    """
    And I place the cursor between "Admin::Log" and "ging"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "lib/admin/logging.rb"

  Scenario: Going to ruby constant which is a controller
    And file "app/controllers/admin/users_controller.rb" exists
    And I clear the buffer and insert:
    """
    Admin::UsersController
    """
    And I place the cursor between "Admin::Use" and "rs"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/controllers/admin/users_controller.rb"

  Scenario: Going to ruby constant which is defined in app/jobs
    And file "app/jobs/admin/foo_bar_job.rb" exists
    And I clear the buffer and insert:
    """
    Admin::FooBarJob
    """
    And I place the cursor between "Foo" and "Bar"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/jobs/admin/foo_bar_job.rb"

  Scenario: Going to a Concern
    And file "app/controllers/concerns/bar.rb" exists
    And I clear the buffer and insert:
    """
    include Bar
    """
    And I place the cursor between "Ba" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/controllers/concerns/bar.rb"

  Scenario: Going to a lib from a ruby constant with an acronym
    And file "lib/html_parser.rb" exists
    And I clear the buffer and insert:
    """
    HTMLParser.new
    """
    And I place the cursor between "HTML" and "Parser"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "lib/html_parser.rb"

  Scenario: Going to a lib from a ruby constant with an acronym that the application declares
    And file "lib/oauth_client.rb" exists
    And I open the app file "config/initializers/inflections.rb"
    And I clear the buffer and insert:
    """
    ActiveSupport::Inflector.inflections(:en) do |inflect|
      # inflect.acronym "RESTful"
      inflect.acronym "OAuth"
    end
    """
    And I save the buffer
    And I open the app file "app/controllers/foos_controller.rb"
    And I clear the buffer and insert:
    """
    OAuthClient.new
    """
    And I place the cursor between "OAuth" and "Client"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "lib/oauth_client.rb"

  Scenario: Going to a model from the parameters of a controller
    And file "app/models/user.rb" exists
    And I clear the buffer and insert:
    """
    params.require(:user).permit(:name)
    """
    And I place the cursor between "require(:us" and "er"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/models/user.rb"

  Scenario: Going to a serializer that a controller renders
    And directory "app/serializers/" exists
    And file "app/serializers/user_serializer.rb" exists
    And I clear the buffer and insert:
    """
    render json: UserSerializer.new(user)
    """
    And I place the cursor between "User" and "Serializer"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/serializers/user_serializer.rb"

  Scenario: Going to a component that a template renders
    And directory "app/components/" exists
    And file "app/components/user_component.rb" exists
    And I open the app file "app/views/users/index.html.erb"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
    render UserComponent.new(user: @user)
    """
    And I place the cursor between "User" and "Component"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/components/user_component.rb"

  Scenario: Going to a model whose singular name ends with an s from a ruby symbol
    And file "app/models/canvas.rb" exists
    And I clear the buffer and insert:
    """
    belongs_to :canvas
    """
    And I place the cursor between "belongs_to :can" and "vas"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/models/canvas.rb"
