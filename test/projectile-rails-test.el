(expectations
 (desc "projectile-rails-sanitize-name"
       (expect "name"
               (projectile-rails-sanitize-name ":name"))
       (expect "name"
               (projectile-rails-sanitize-name "/name"))
       (expect "path/name"
               (projectile-rails-sanitize-name "/path/name"))
       (expect "name"
               (projectile-rails-sanitize-name "'name'"))
       (expect "name"
               (projectile-rails-sanitize-name "\"name\""))
       (expect "::Name"
               (projectile-rails-sanitize-name "::Name")))
 (desc "projectile-rails-declassify"
       (expect "user"
               (projectile-rails-declassify "user"))
       (expect "memberships"
               (projectile-rails-declassify "Memberships"))
       (expect "users_controller"
               (projectile-rails-declassify "UsersController"))
       (expect "admin/users_controller"
               (projectile-rails-declassify "Admin::UsersController"))
       (expect "/admin/user"
               (projectile-rails-declassify "::Admin::User"))
       (expect "users/index.html.erb"
               (projectile-rails-declassify "users/index.html.erb"))
       (expect "html_parser"
               (projectile-rails-declassify "HTMLParser"))
       (expect "api/v1/oauth2_client"
               (projectile-rails-declassify "API::V1::Oauth2Client"))
       (expect "parse_url"
               (projectile-rails-declassify "ParseURL"))
       (desc "acronyms of the application"
             (expect '("oauth_client" "my_oauth_client" "/oauth_client" "graphql_controller" "html_api_controller" "api/v1/oauth2_client" "apiary/html_parser" "users_controller")
                     (with-mock
                      (stub projectile-rails--acronyms => '("OAuth" "GraphQL" "HTML" "API"))
                      (mapcar #'projectile-rails-declassify
                              '("OAuthClient" "MyOAuthClient" "::OAuthClient" "GraphQLController" "HTMLAPIController" "API::V1::OAuth2Client" "Apiary::HTMLParser" "UsersController"))))))
 (desc "projectile-rails-classify"
       (expect '("Admin" "OrderItem")
               (projectile-rails-classify "admin/order_item"))
       (desc "acronyms of the application"
             (expect '("API" "OAuthToken")
                     (with-mock
                      (stub projectile-rails--acronyms => '("OAuth" "API"))
                      (projectile-rails-classify "api/oauth_token"))))
       (desc "when the underscore is a part of a word"
             (expect '("Admin" "OrderItem")
                     (with-temp-buffer
                       (modify-syntax-entry ?_ "w" (set-syntax-table (make-syntax-table)))
                       (projectile-rails-classify "admin/order_item")))))
 (desc "projectile-rails-hash-keys"
       (expect '("baz" "bar" "foo")
               (let ((hash (make-hash-table :test 'equal)))
                 (puthash "foo" 1 hash)
                 (puthash "bar" 1 hash)
                 (puthash "baz" 1 hash)
                 (projectile-rails-hash-keys hash)))))
