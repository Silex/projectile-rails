Feature: Going from a template to a template at point
  In order to do find fast templates and partials at point
  As a user
  I want to be able to run projectile-rails command and jump to the template or partial at point


Scenario: Going from: render 'index'
  And file "app/views/users/index.html.erb" exists
  And I open the app file "app/views/users/new.html.erb"
  Given I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'index'
  """
  And I place the cursor between "ind" and "ex"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/index.html.erb"

Scenario: Going from: render 'users/index'
  And file "app/views/users/index.html.erb" exists
  And I open the app file "app/views/users/new.html.erb"
  Given I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'users/index'
  """
  And I place the cursor between "ind" and "ex"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/index.html.erb"

Scenario: Going from: render 'admin/users/index'
  And file "app/views/admin/users/index.html.haml" exists
  And I open the app file "app/views/users/new.html.erb"
  Given I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'admin/users/index'
  """
  And I place the cursor between "ind" and "ex"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/admin/users/index.html.haml"

Scenario: Going from: render 'users/user'
  And file "app/views/users/_user.html.erb" exists
  And I open the app file "app/views/users/new.html.erb"
  Given I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'users/user'
  """
  And I place the cursor between "use" and "r"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/_user.html.erb"

Scenario: Going from: render 'user'
  And file "app/views/users/_user.html.erb" exists
  And I open the app file "app/views/users/new.html.erb"
  Given I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'user'
  """
  And I place the cursor between "use" and "r"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/_user.html.erb"

Scenario: Going to a template in application/ dir from: render 'user'
  Given file "app/views/application/_foo.html.erb" exists
  And I open the app file "app/views/users/new.html.erb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'foo'
  """
  When I place the cursor between "fo" and "o"
  And I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/application/_foo.html.erb"

Scenario: Preferring the template next to the current one over the one in application/ dir
  Given file "app/views/users/_shared.html.erb" exists
  And file "app/views/application/_shared.html.erb" exists
  And I open the app file "app/views/users/new.html.erb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'shared'
  """
  And I place the cursor between "sha" and "red"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/_shared.html.erb"

Scenario: Going to a template that does not exist, in a directory that does not exist
  Given I open the app file "app/views/users/new.html.erb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'missing/menu'
  """
  And I place the cursor between "me" and "nu"
  Then running "projectile-rails-goto-file-at-point" should fail with "Could not find the html template menu"

Scenario: Going to an HTML partial from a JavaScript template
  Given file "app/views/users/_user.html.erb" exists
  And I open the app file "app/views/users/create.js.erb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'users/user'
  """
  And I place the cursor between "users/us" and "er"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/_user.html.erb"

Scenario: Going to an HTML partial from a Turbo Stream template
  Given file "app/views/users/_user.html.erb" exists
  And I open the app file "app/views/users/create.turbo_stream.erb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'users/user'
  """
  And I place the cursor between "users/us" and "er"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/_user.html.erb"

Scenario: Preferring the JavaScript partial from a JavaScript template
  Given file "app/views/users/_user.html.erb" exists
  And file "app/views/users/_user.js.erb" exists
  And I open the app file "app/views/users/create.js.erb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'users/user'
  """
  And I place the cursor between "users/us" and "er"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in file "app/views/users/_user.js.erb"

Scenario: Not going to an HTML partial from a JSON template
  Given file "app/views/users/_user.html.erb" exists
  And I open the app file "app/views/users/show.json.erb"
  And I turn on projectile-rails-mode
  And I clear the buffer and insert:
  """
  render 'users/user'
  """
  And I place the cursor between "users/us" and "er"
  When I run "projectile-rails-goto-file-at-point"
  Then I am in a dired buffer "app/views/users/"
