Feature: Going to a stylesheet file from assets pipeline manifest

Scenario: Going to file from: *= require user
    Given file "app/assets/stylesheets/user.css" exists
    And I open the app file "app/assets/stylesheets/application.css"
    And I turn on projectile-rails-mode
    And I insert:
    """
     *= require user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/stylesheets/user.css"

Scenario: Going to file from: *= require ./user
    Given file "app/assets/stylesheets/user.css" exists
    And I open the app file "app/assets/stylesheets/application.css"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     *= require ./user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/stylesheets/user.css"

Scenario: Going to file in foo directory from: *= require foo/bar
    Given file "app/assets/stylesheets/foo/" exists
    And file "app/assets/stylesheets/foo/bar.css" exists
    And I open the app file "app/assets/stylesheets/application.css"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     *= require foo/bar
    """
    And I place the cursor between "fo" and "o"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/stylesheets/foo/bar.css"

Scenario: Going to file in lib/assets/bar directory from: *= require bar/baz
    Given file "lib/assets/stylesheets/bar/" exists
    And file "lib/assets/stylesheets/bar/baz.css" exists
    And I open the app file "app/assets/stylesheets/application.css"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
     *= require bar/baz
    """
    And I place the cursor between "ba" and "z"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "lib/assets/stylesheets/bar/baz.css"

Scenario: Going to a partial from: @import "shared/mixins"
    Given directory "app/assets/stylesheets/shared/" exists
    And file "app/assets/stylesheets/shared/_mixins.scss" exists
    And I open the app file "app/assets/stylesheets/application.scss"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
    @import "shared/mixins";
    """
    And I place the cursor between "mix" and "ins"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/stylesheets/shared/_mixins.scss"

Scenario: Going to a file of another directory from: @import "../base/colors"
    Given directory "app/assets/stylesheets/admin/" exists
    And directory "app/assets/stylesheets/base/" exists
    And file "app/assets/stylesheets/base/colors.scss" exists
    And I open the app file "app/assets/stylesheets/admin/page.scss"
    And I turn on projectile-rails-mode
    And I clear the buffer and insert:
    """
    @import "../base/colors";
    """
    And I place the cursor between "col" and "ors"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/stylesheets/base/colors.scss"

Scenario: Going to file from: *= require user, without the mode and public/stylesheets
    Given file "app/assets/stylesheets/user.css" exists
    And I open the app file "app/assets/stylesheets/application.css"
    And I clear the buffer and insert:
    """
     *= require user
    """
    And I place the cursor between "use" and "r"
    When I run "projectile-rails-goto-file-at-point"
    Then I am in file "app/assets/stylesheets/user.css"
