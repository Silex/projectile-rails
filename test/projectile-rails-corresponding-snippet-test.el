(expectations
 (desc "projectile-rails-corresponding-snippet"
       (desc "project directory ending in app"
             (expect "module Foo"
                     (with-mock
                      (stub buffer-file-name => "/home/me/myapp/app/services/foo/bar.rb")
                      (stub projectile-rails-root => "/home/me/myapp/")
                      (car (s-lines (projectile-rails-corresponding-snippet))))))
       (desc "project directory below a directory named lib"
             (expect "class Foo::BarJob < ${1:ApplicationJob}"
                     (with-mock
                      (stub buffer-file-name => "/var/lib/shop/app/jobs/foo/bar_job.rb")
                      (stub projectile-rails-root => "/var/lib/shop/")
                      (car (s-lines (projectile-rails-corresponding-snippet)))))
             (expect "module Foo"
                     (with-mock
                      (stub buffer-file-name => "/var/lib/shop/app/services/foo/bar.rb")
                      (stub projectile-rails-root => "/var/lib/shop/")
                      (car (s-lines (projectile-rails-corresponding-snippet))))))
       (desc "engine inside the project"
             (expect "module Foo"
                     (with-mock
                      (stub buffer-file-name => "/home/me/shop/engines/myapp/app/services/foo/bar.rb")
                      (stub projectile-rails-root => "/home/me/shop/")
                      (car (s-lines (projectile-rails-corresponding-snippet))))))
       (desc "indentation with tabs"
             (expect "module Foo\n    ${1:module} Bar\n\t$2\n    end\nend"
                     (with-mock
                      (stub buffer-file-name => "/home/me/shop/lib/foo/bar.rb")
                      (stub projectile-rails-root => "/home/me/shop/")
                      (let ((ruby-indent-level 4)
                            (tab-width 8)
                            (indent-tabs-mode t))
                        (projectile-rails-corresponding-snippet)))))
       (desc "customized snippets"
             (expect "class Foo::BarJob # Foo::BarJob"
                     (with-mock
                      (stub buffer-file-name => "/home/me/shop/app/jobs/foo/bar_job.rb")
                      (stub projectile-rails-root => "/home/me/shop/")
                      (let ((projectile-rails-snippets
                             (cons '("/app/jobs/\\(.+\\)\\.rb\\'" . "class %s # %s") projectile-rails-snippets)))
                        (projectile-rails-corresponding-snippet))))
             (expect "module Foo\n  class BarJob < ApplicationJob\n    $2\n  end\nend"
                     (with-mock
                      (stub buffer-file-name => "/home/me/shop/app/jobs/foo/bar_job.rb")
                      (stub projectile-rails-root => "/home/me/shop/")
                      (let ((ruby-indent-level 2)
                            (tab-width 8)
                            (indent-tabs-mode nil)
                            (projectile-rails-snippets
                             (cons '("/app/jobs/\\(.+\\)\\.rb\\'" . (lambda (name) (projectile-rails-nested-snippet "class %s < ApplicationJob" name)))
                                   projectile-rails-snippets)))
                        (projectile-rails-corresponding-snippet))))
             (expect nil
                     (with-mock
                      (stub buffer-file-name => "/home/me/shop/app/jobs/foo/bar_job.rb")
                      (stub projectile-rails-root => "/home/me/shop/")
                      (let ((projectile-rails-expand-snippet-with-magic-comment t)
                            (projectile-rails-snippets (cons '("/app/jobs/\\(.+\\)\\.rb\\'" . ignore) projectile-rails-snippets)))
                        (projectile-rails-corresponding-snippet)))))))
