Feature: Using rake
  In order to use rake
  As a user
  I want to be able to run a rake tasks from Emacs

Background:
  Given I open the app file "app/models/user.rb"
  And I turn on projectile-rails-mode

Scenario: Running about task
  When I run command "projectile-rails-rake" selecting "about"
  And I switch to buffer "*projectile-rails-compilation*"
  Then I should see "bundle exec rake about"

@rake-question
Scenario: Answering a question of a task
  Given rake asks whether to drop the database
  When I run command "projectile-rails-rake" selecting "db:drop"
  And I switch to buffer "*projectile-rails-compilation*"
  Then key "C-c C-k" should be mapped to "kill-compilation"
  When I answer "n" to the task
  Then I should see "answer: n."
  And key "q" should be mapped to "quit-window"
  And key "g" should be mapped to "recompile"
  When I place the cursor between "config/rou" and "tes"
  And I press "RET"
  Then I am in file "config/routes.rb"

@rake-question @rake-password
Scenario: Giving a password to a task
  Given rake asks for a password, which is "sesame"
  When I run command "projectile-rails-rake" selecting "db:drop"
  And I switch to buffer "*projectile-rails-compilation*"
  And I wait for the task to finish
  Then I should see "SESAME"
  And I should not see "sesame"
