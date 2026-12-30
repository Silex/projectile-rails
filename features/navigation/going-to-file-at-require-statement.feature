Feature: Going from a ruby file from require line
  In order to do find fast required file or gem
  As a user
  I want to be able to run projectile-rails command and jump to the file or gem at point

Scenario: Going at: require_relative './admin/logging'
  Given file "lib/admin/logging.rb" exists
  And I open the app file "lib/logging.rb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  require_relative './admin/logging'
  """
  And I place the cursor between "log" and "ging"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "lib/admin/logging.rb"

Scenario: Going at: require_relative 'admin/logging'
  Given file "lib/admin/logging.rb" exists
  And I open the app file "lib/logging.rb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  require_relative 'admin/logging'
  """
  And I place the cursor between "log" and "ging"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "lib/admin/logging.rb"

Scenario: Going to gem at line: require 'foo'
  Given there is foo gem in directory "vendor/foo/"
  And I open the app file "Gemfile"
  And I clear the buffer and insert:
  """
  gem 'foo', '0.0.0', path: './vendor/foo'
  """
  And I save the buffer
  And I open the app file "app/models/user.rb"
  And I clear the buffer and insert:
  """
  require 'foo'
  """
  When I place the cursor between "'fo" and "o'"
  And I turn on projectile-rails-mode
  And I run "projectile-rails-goto-file-at-point"
  Then I am in a dired buffer "vendor/foo/"

Scenario: Going to gem at line: require 'fo', which is only a part of the name of a gem
  Given there is foo gem in directory "vendor/other_foo/"
  And I open the app file "Gemfile"
  And I clear the buffer and insert:
  """
  gem 'foo', '0.0.0', path: './vendor/other_foo'
  """
  And I save the buffer
  And I open the app file "app/models/user.rb"
  And I clear the buffer and insert:
  """
  require 'fo'
  """
  When I place the cursor between "'f" and "o'"
  And I turn on projectile-rails-mode
  Then running "projectile-rails-goto-file-at-point" should fail with "Could not find gem fo"

Scenario: Going to gem at a line that only has the option require: 'foo/bar'
  Given there is foo gem in directory "vendor/required_foo/"
  And I open the app file "Gemfile"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  gem 'foo', '0.0.0', path: './vendor/required_foo',
    require: 'foo/bar'
  """
  And I save the buffer
  When I place the cursor between "foo/b" and "ar"
  And I run "projectile-rails-goto-file-at-point"
  Then I am in a dired buffer "vendor/required_foo/"
