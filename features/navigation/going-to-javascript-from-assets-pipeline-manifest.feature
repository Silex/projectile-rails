Feature: Going to a javascript file from assets pipeline manifest

Scenario: Going to file from: //= require user
    Given file "app/assets/javascripts/user.js" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/user.js"

Scenario: Going to file from: //= require user.js
    Given file "app/assets/javascripts/user.js" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require user.js
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/user.js"

Scenario: Going to file from: //= require ./user
    Given file "app/assets/javascripts/user.js" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require ./user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/user.js"

Scenario: Going to file in app/assets/foo directory from: //= require foo/bar
    Given file "app/assets/javascripts/foo/" exists
    And file "app/assets/javascripts/foo/bar.js" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require foo/bar
    """
    And I place the cursor between "fo" and "o"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/foo/bar.js"

Scenario: Going to file in lib/assets/bar directory from: //= require bar/baz
    Given file "lib/assets/javascripts/bar/" exists
    And file "lib/assets/javascripts/bar/baz.js" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require bar/baz
    """
    And I place the cursor between "ba" and "z"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "lib/assets/javascripts/bar/baz.js"

Scenario: Going to file from: //= require user, next to a file whose name ends the same
    Given file "app/assets/javascripts/admin_user.js" exists
    And directory "app/assets/javascripts/admin/" exists
    And file "app/assets/javascripts/admin/user.js" exists
    And file "app/assets/javascripts/user.js" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/user.js"

Scenario: Going to file next to the manifest from: //= require ./user
    Given directory "app/assets/javascripts/admin/" exists
    And file "app/assets/javascripts/admin/user.js" exists
    And file "app/assets/javascripts/user.js" exists
    And I open the app file "app/assets/javascripts/admin/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require ./user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/admin/user.js"

Scenario: Going to file from: //= require jquery, next to a file whose name starts the same
    Given file "app/assets/javascripts/jquery.cookie.js" exists
    And file "app/assets/javascripts/jquery.js" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require jquery
    """
    And I place the cursor between "jque" and "ry"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/jquery.js"

Scenario: Going to a file with another extension from: //= require user
    Given file "app/assets/javascripts/user.js.erb" exists
    And I open the app file "app/assets/javascripts/application.js"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     //= require user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/javascripts/user.js.erb"

Scenario: Going to a file that does not exist
  Given I open the app file "app/assets/javascripts/application.js"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  //= require missing
  """
  And I place the cursor between "miss" and "ing"
  Then running "projectile-rails-goto-file-at-point" should fail with "Could not find the asset missing"
