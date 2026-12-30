# AGENTS.md

This file covers only what is specific to this repo.

## What this is

`projectile-rails` is an Emacs minor mode for working on Rails applications, built on
[Projectile](https://github.com/bbatsov/projectile): finders for the Rails resources, going to the
file at point, and buffers for the Rails console, server, rake and generators. MELPA distributes it
from this repository, so it must stay loadable on every Emacs version of the CI matrix.

It is versioned as an application, not as a library.

## Layout

- `projectile-rails.el`: the whole package. Its header is the only place that states the version,
  the minimum Emacs version and the dependencies; `Cask` reads them from there.
- `test/`: unit tests, written with `ert-expectations` and `el-mock`. A new `*-test.el` file is
  loaded without being listed anywhere.
- `features/`: [Ecukes](https://github.com/ecukes/ecukes) scenarios, which drive the commands in a
  Rails application made of empty files in a temporary directory. `support/env.el` creates it.

yasnippet, hydra, discover.el and rspec-mode are optional: the package must compile and load without
them.

## Build & verify

The tools run through [Cask](https://github.com/cask/cask). Run `cask install` once, then:

| Command                                          | Does                                         |
| ------------------------------------------------ | -------------------------------------------- |
| `make compile`                                   | byte-compile, with the warnings as errors    |
| `make unit-test`                                 | run the unit tests                           |
| `make integration-test`                          | run all the scenarios                        |
| `cask exec ecukes --quiet features/rake.feature` | run the scenarios of one file                |
| `make lint`                                      | run package-lint, which downloads from MELPA |

- The scenarios need Ruby and the `bundle` executable.
- CI skips the scenarios tagged `@no_ci`, which run `rails server`. Run `make integration-test`
  locally after a change to the server buffer.
- Test on the oldest Emacs version of the CI matrix as well as on the newest: their byte-compilers
  give different warnings, and Comint and Compilation mode differ.

The README's Contribution section has a command that runs CI's checks in a container, on the latest
Emacs. For another version of the CI matrix, use the `<version>-ci-cask` tag of the image.

## Releases

The tags up to `v0.22.0` have a `v` prefix. The next ones are the bare version, such as `0.23.0`.
