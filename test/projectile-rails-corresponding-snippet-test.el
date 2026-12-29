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
                      (car (s-lines (projectile-rails-corresponding-snippet))))))))
