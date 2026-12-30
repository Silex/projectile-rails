(defun projectile-rails-test-spring-p (root pid-file)
  "Return whether Spring runs for the application in ROOT.
PID-FILE is the only file that exists. The host of ROOT runs Ruby 3.4.1
as the user 1000."
  (cl-letf (((symbol-function 'projectile-rails-root) (lambda () root))
            ((symbol-function 'temporary-file-directory) (lambda () (concat (file-remote-p root) "/tmp/")))
            ((symbol-function 'shell-command-to-string) (lambda (_) "3.4.1\n/run/user/1000\n1000"))
            ((symbol-function 'file-exists-p) (lambda (file) (equal file pid-file))))
    (projectile-rails-spring-p)))

(expectations
 (desc "projectile-rails-spring-p"
       (desc "for each version of Spring"
             (expect '(t t t t nil)
                     (--map (projectile-rails-test-spring-p "/shop/" it)
                            (list "/shop/tmp/spring/spring.pid"
                                  (format "/tmp/spring/%s.pid" (md5 "/shop"))
                                  (format "/run/user/1000/spring/%s.pid" (md5 "3.4.1/shop"))
                                  (format "/run/user/1000/spring-1000/%s.pid" (md5 "3.4.1/shop"))
                                  "/run/user/1000/spring-1000/other.pid"))))
       (desc "on another host"
             (expect '(t t t nil)
                     (--map (projectile-rails-test-spring-p "/ssh:web:/shop/" it)
                            (list "/ssh:web:/shop/tmp/spring/spring.pid"
                                  (format "/ssh:web:/tmp/spring/%s.pid" (md5 "/shop"))
                                  (format "/ssh:web:/run/user/1000/spring-1000/%s.pid" (md5 "3.4.1/shop"))
                                  (format "/run/user/1000/spring-1000/%s.pid" (md5 "3.4.1/shop"))))))))
