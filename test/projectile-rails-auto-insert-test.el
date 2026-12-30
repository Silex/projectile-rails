(expectations
 (desc "projectile-rails--setup-auto-insert"
       (expect 0
               (let ((auto-insert-alist nil))
                 (with-mock
                  (stub projectile-rails-root => "/home/me/c++/shop/")
                  (projectile-rails--setup-auto-insert)
                  (string-match-p (caaar auto-insert-alist) "/home/me/c++/shop/app/models/user.rb")))))
 (desc "turning on the mode outside a Rails application"
       (expect t
               (cl-letf (((symbol-function 'yas-expand-snippet) #'ignore)
                         (projectile-rails-expand-snippet t))
                 (with-temp-buffer
                   (with-mock
                    (stub projectile-rails-root => nil)
                    (projectile-rails-mode 1)
                    projectile-rails-mode))))))
