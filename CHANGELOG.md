# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com).

## [0.22.0] - 2021-06-25

### Added

- `projectile-rails-compilation-buffer-maximum-size` limits the size of the server buffer, to 500
  lines by default, so that a long log no longer slows Emacs down.

### Changed

- `dash` 2.18.1 or later is required.

### Fixed

- The snippets for modules and classes nested in other modules are indented.
- Opening a new Ruby file that has no snippet no longer raises an error.

## [0.21.0] - 2021-02-18

### Changed

- The snippets of new files are inserted by `auto-insert-mode`, which must be enabled.
- `cl-lib` replaces the deprecated `cl`.

### Fixed

- `projectile-rails-console` works with irb 1.2.0 and later.
- Snippets are no longer indented a second time by yasnippet.
- The package loads on Emacs versions where `define-obsolete-variable-alias` requires a version.

## [0.20.0] - 2020-01-09

### Changed

- The commands have no key prefix by default, since Emacs reserves `C-c` and a letter for users. The
  README shows how to bind `projectile-rails-command-map` to `C-c r` again.

## [0.19.1] - 2019-12-26

### Fixed

- `projectile-rails-dbconsole` works with the Emacs versions that pass a buffer name to the function
  that starts the SQL client.

## [0.19.0] - 2019-11-02

### Added

- `projectile-rails-custom-dbconsole-command` sets the command of `projectile-rails-dbconsole`.
- The `projectile-rails-find-*` commands work with `ivy-resume`.

### Changed

- `projectile-rails-verify-root-files` replaces `projectile-rails-verify-root-file` and holds a list
  of files. A project that has `config/environment.rb` but no `config/routes.rb` is now recognized.
- Snippets are inserted in Rails projects only.

### Fixed

- The finders work when the Rails application is in a subdirectory of the project.

## [0.18.0] - 2019-07-06

### Added

- `projectile-rails-custom-console-command`, `projectile-rails-custom-server-command`,
  `projectile-rails-custom-generate-command` and `projectile-rails-custom-destroy-command` replace
  the command that is run, whichever preloader is active.
- `projectile-rails-expand-snippet-with-magic-comment` adds the `frozen_string_literal` comment to
  the snippets of new files.

## [0.17.0] - 2019-01-10

### Added

- Snippet for new jobs.

### Changed

- The package follows the `projectile-dir-files` of Projectile 2.0.0.
- `projectile-rails-find-environment` shows the files of `config/environments/` with their
  directory.
- The server buffer handles the output faster.

### Fixed

- Snippets are indented with the settings of the Ruby mode.
- `projectile-rails-find-migration` lists the migrations again.

## [0.16.2] - 2018-04-27

### Added

- `projectile-rails-views-goto-file-at-point`, `projectile-rails-stylesheet-goto-file-at-point`,
  `projectile-rails-javascript-goto-file-at-point` and `projectile-rails-ruby-goto-file-at-point`
  each do one part of `projectile-rails-goto-file-at-point`.

### Fixed

- Going to an asset whose name is written with its extension.

## [0.16.1] - 2017-11-03

### Fixed

- `helm-projectile` no longer shows the files of the previous project after switching projects.

## [0.16.0] - 2017-09-01

### Added

- The snippet for new models inherits from `ApplicationRecord` when the application has it.
- Highlighting of `after_create_commit`, `after_update_commit`, `after_destroy_commit` and
  `redirect_back`.

### Changed

- The Rails root is cached, which makes the finders faster.

### Fixed

- Missing `json` requirement.

## [0.15.0] - 2017-05-31

### Added

- Support for the webpack integration of Rails 5.1: `projectile-rails-find-component`,
  `projectile-rails-find-webpack` and `projectile-rails-goto-package`.
- `projectile-rails-root-file` and `projectile-rails-verify-root-file` set the files that identify a
  Rails application.

## [0.14.0] - 2017-03-15

### Fixed

- `projectile-rails-console` no longer raises an error when Spring has started since the console was
  opened.

## [0.13.1] - 2017-03-01

### Fixed

- The snippet for new helpers is a module instead of a class.

## [0.13.0] - 2017-01-15

### Added

- Highlighting of more methods in migrations, such as `add_reference`, `add_foreign_key` and
  `transaction`.

## [0.12.1] - 2016-11-30

### Fixed

- Setting `projectile-rails-expand-snippet` to nil disables the snippets again.

## [0.12.0] - 2016-11-09

### Added

- `projectile-rails-global-mode` turns the mode on in the buffers of Rails projects. It replaces
  `projectile-rails-on` in `projectile-mode-hook`, which no longer works since Projectile became a
  global mode.

### Fixed

- Missing `cl` requirement.

## [0.11.0] - 2016-09-25

### Added

- Going to a constant that starts with `::`.
- Going to a constant that is defined inside the class of the current file.

### Changed

- Going to a constant is much faster, and offers the files closest to the current one first.

## [0.10.2] - 2016-08-30

### Fixed

- Detection of a running Spring.
- `projectile-rails-dbconsole` works with Spring.
- The `projectile-rails-find-current-*` commands work from the controller tests of Minitest.

## [0.10.1] - 2016-06-27

### Changed

- The `projectile-rails-keyword-face` face replaces the `projectile-rails-font-lock-face-name`
  option.

### Fixed

- Byte-compiler warnings.

## [0.10.0] - 2016-06-19

### Changed

- Going to a plural name, such as the argument of `has_many`, finds the model in the same way as
  going to a constant, so a model inside a module is found too.

## [0.9.2] - 2016-05-19

### Changed

- Going to a constant uses its full name, such as `Foo::Bar`, and asks which file to open when
  several match.

## [0.9.1] - 2016-05-09

### Added

- Key bindings for `projectile-rails-dbconsole`.

### Changed

- `projectile-rails-dbconsole` uses Spring or Zeus when it is running.

## [0.9.0] - 2016-04-17

### Added

- `projectile-rails-dbconsole` opens the database of the application in a SQL buffer.

## [0.8.3] - 2016-04-13

### Fixed

- The mode is turned on only inside a Projectile project.

## [0.8.2] - 2016-04-07

### Fixed

- Commands that try several files no longer stop with an error at the first missing one, which they
  did since 0.8.1.

## [0.8.1] - 2016-04-07

### Fixed

- The finders work in a project opened through a symbolic link.

## [0.8.0] - 2016-04-06

### Added

- Support for Rails engines. A Rails project is now recognized by `config/routes.rb` instead of
  `config/environment.rb`, and logs are also searched in the dummy application of an engine.

## [0.7.2] - 2016-04-02

### Fixed

- The body of the snippet for new concerns is indented.

## [0.7.1] - 2016-04-01

### Added

- `projectile-rails-console` lets you edit the command when called with a prefix argument.
- `projectile-rails-find-controller` also lists the files whose name does not end in
  `_controller.rb`, such as concerns.

### Fixed

- Snippets expand when `yas-minor-mode` is off.
- The body of the snippet for new specs is indented.

## [0.7.0] - 2016-02-04

### Added

- `projectile-rails-vanilla-command`, `projectile-rails-spring-command` and
  `projectile-rails-zeus-command` set the commands that run Rails, Spring and Zeus.

## [0.6.7] - 2015-11-26

### Added

- Going to a constant also searches the `concerns/` directories.

### Changed

- Emacs 24.3 or later is required.
- The Rails root is the closest directory that has a `Gemfile`, so the application can be in a
  subdirectory of the project.
- The snippet for new specs requires `rails_helper` and starts with `RSpec.describe`.

## [0.6.6] - 2015-11-02

### Changed

- The links of the server buffer are made with `forward-line` instead of `next-line`, which is meant
  for interactive use.

## [0.6.5] - 2015-11-02

### Fixed

- Choosing between several files in the `projectile-rails-find-current-*` commands.

## [0.6.4] - 2015-11-02

### Added

- `projectile-rails-find-serializer` and `projectile-rails-find-current-serializer`.
- `projectile-rails-find-locale` in the discover.el menu.

### Fixed

- Opening a new file that has no snippet no longer raises an error.

## [0.6.3] - 2015-09-13

### Fixed

- Typing the name of a file that does not exist in the `projectile-rails-find-current-*` commands
  creates it.

## [0.6.2] - 2015-08-31

### Fixed

- Definition of the hydras.

## [0.6.1] - 2015-08-26

### Fixed

- The package loads on Emacs versions that have no `macrop` function.

## [0.6.0] - 2015-08-24

### Added

- Integration with [hydra](https://github.com/abo-abo/hydra).

## [0.5.0] - 2015-04-22

### Added

- `projectile-rails-server` runs `rails server` in a buffer with links to the controllers and the
  templates. `projectile-rails-server-mode-ansi-colors` turns its colors off.
- `projectile-rails-destroy` runs `rails destroy`.
- `projectile-rails-extract-region` moves the region to a partial and inserts the `render` call.
- Finders for javascripts, stylesheets, migrations, tests, fixtures, features, initializers,
  environments, locales, mailers, layouts, validators, jobs and rake tasks.
- `projectile-rails-find-current-*` commands for javascripts, stylesheets, migrations, tests and
  fixtures.
- `projectile-rails-goto-seeds` opens `db/seeds.rb`.
- `projectile-rails-goto-file-at-point` works in a `Gemfile`, on the `require` lines of
  CoffeeScript, the `@import` lines of Sass, `javascript_include_tag` and `stylesheet_link_tag`. It
  also searches templates in `app/views/application/`.
- The finders can create a new file.
- Support for Spring, and for the `ZEUSSOCK` environment variable of Zeus.
- Completion of the generator names with `TAB` in `projectile-rails-generate` and
  `projectile-rails-destroy`.
- Snippet for new concerns.
- Integration with [discover.el](https://github.com/mickeynp/discover.el).
- `projectile-rails-add-keywords` turns the highlighting of the Rails keywords off.
- Highlighting of the `*_action` methods in controllers, of `enum` in models, and of `reversible`,
  `revert`, `announce` and `change_column_null` in migrations.

### Changed

- The console, the server, rake and the generators are also available under `C-c r !`, and several
  other key bindings changed.
- The finders show short file names.
- Rake tasks are run by the `rake` package, which is a new dependency, as is `f`.

## [0.3.0] - 2013-12-02

### Added

- Finders for models, controllers, views, helpers, libs, specs and logs, and for the model,
  controller, view, helper and spec of the current file.
- `projectile-rails-goto-file-at-point` goes to the constant, template, required file or gem at
  point.
- Commands that open the `Gemfile`, `config/routes.rb`, `db/schema.rb` and `spec/spec_helper.rb`.
- `projectile-rails-console`, `projectile-rails-rake` and `projectile-rails-generate`, which use
  Zeus when it is running.
- Snippets for new Ruby files, with yasnippet.
- Highlighting of the Rails keywords.
