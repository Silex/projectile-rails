(require 'f)

(defvar projectile-rails-support-path
  (f-dirname load-file-name))

(defvar projectile-rails-features-path
  (f-parent projectile-rails-support-path))

(defvar projectile-rails-root-path
  (f-parent projectile-rails-features-path))

(add-to-list 'load-path projectile-rails-root-path)

(defvar projectile-rails-test-app-path
  (f-canonical (concat (make-temp-file "projectile-rails-test" t) "/")))

(defconst projectile-rails-test-app-files
  '("app/"
    "app/assets/"
    "app/assets/javascripts/"
    "app/assets/stylesheets/"
    "app/models/"
    "app/models/admin/"
    "app/models/concerns/"
    "app/controllers/"
    "app/controllers/admin/"
    "app/controllers/concerns/"
    "app/helpers/"
    "app/views/"
    "app/views/users/"
    "app/views/admin/"
    "app/views/admin/users/"
    "app/views/layouts/"
    "app/views/application/"
    "app/javascript/"
    "app/javascript/packs/"
    "app/jobs/"
    "app/jobs/admin/"
    "app/mailers/"
    "config/"
    "config/environments/"
    "config/environment.rb"
    "config/initializers/"
    "config/locales/"
    "config/webpack/"
    "config/webpack/configuration.js"
    "db/"
    "db/migrate/"
    "lib/"
    "lib/admin/"
    "lib/assets/"
    "lib/assets/javascripts/"
    "lib/assets/stylesheets/"
    "public/"
    "public/javascripts/"
    "log/"
    "spec/"
    "spec/lib/"
    "spec/models/"
    "spec/controllers/"
    "spec/controllers/admin/"
    "test/"
    "test/controllers/"
    "features/"
    "tmp/"
    "vendor/"
    "vendor/engine/"
    "package.json"
    "Gemfile"
    "Rakefile"
    "config/routes.rb")
  "The files and directories of the application at the start of a scenario.")

(defvar projectile-rails-test-spring-pid-file
  (concat
   temporary-file-directory
   "spring/"
   (md5 projectile-rails-test-app-path 0 -1)
   ".pid"))

(defvar projectile-rails-test-zeus-pid-file
  (concat projectile-rails-test-app-path ".zeus.sock"))

(defun projectile-rails-test-touch-file (filepath)
  (let ((fullpath (expand-file-name filepath projectile-rails-test-app-path)))
    (unless (file-exists-p fullpath)
      (if (s-ends-with? "/" fullpath)
          (make-directory fullpath)
        (f-touch fullpath)))))

(defun projectile-rails-test-create-foo-gem (dir)
  (make-directory (concat projectile-rails-test-app-path dir))
  (find-file (concat projectile-rails-test-app-path dir "foo.gemspec"))
  (insert "Gem::Specification.new do |spec|
  spec.name          = 'foo'
  spec.summary       = 'Bar'
  spec.authors       = 'baz'
  spec.version       = '0.0.0'
end")
  (save-buffer))

(defun projectile-rails-test-create-fake-bundle (script)
  "Put a bundle executable that runs SCRIPT, in sh, first in PATH."
  (let* ((dir (concat projectile-rails-test-app-path "tmp/bin/"))
         (bundle (concat dir "bundle")))
    (make-directory dir t)
    (f-write-text (concat "#!/bin/sh\n" script) 'utf-8 bundle)
    (set-file-modes bundle #o755)
    (setenv "PATH" (concat dir path-separator (getenv "PATH")))))

(defun projectile-rails-test-reset-app ()
  "Delete the files that the previous scenario left in the application."
  (--each (directory-files projectile-rails-test-app-path t directory-files-no-dot-files-regexp)
    (f-delete it t))
  (mapc #'projectile-rails-test-touch-file projectile-rails-test-app-files))

(defun projectile-rails-test-kill-buffers ()
  "Kill the buffers of the application.
One left visiting a file makes a later `find-file' ask whether to reread
it from disk."
  (--each (buffer-list)
    (with-current-buffer it
      (when (or projectile-rails-mode
                (and (or buffer-file-name (derived-mode-p 'dired-mode))
                     (file-in-directory-p default-directory projectile-rails-test-app-path)))
        ;; Internal buffers such as " *load*" are still in use by ecukes.
        (if (string-prefix-p " " (buffer-name))
            (projectile-rails-mode -1)
          (kill-buffer))))))

(require 'espuds)
(require 'ert)

;; Ecukes writes it in the current directory, which is the deleted application at the end.
(setq ecukes-failing-scenarios-file (f-expand ".ecukes-failing-scenarios" projectile-rails-root-path))

;; Ecukes runs no scenario when a step has no definition, but exits with 0.
(add-hook 'ecukes-reporter-steps-without-definition-hook (lambda (_steps) (kill-emacs 1)) t)

;; After an error, Emacs 31 reads the script of Ecukes again from its start, so
;; the scenarios would run a second time in the deleted application.
(add-hook 'ecukes-reporter-end-hook
          (lambda (stats)
            (when (> (alist-get 'steps-failed stats) 0)
              (ecukes-quit 1)))
          t)

(Setup
 ;; This needs to be set before the package is required.
 (setq projectile-rails-keymap-prefix (kbd "C-c r"))

 (require 'yasnippet)
 (require 'rspec-mode)
 (require 'projectile-rails)

 (projectile-rails-test-touch-file (concat temporary-file-directory "spring/"))

 (setq kill-buffer-query-functions nil
       projectile-completion-system 'default
       projectile-indexing-method 'native
       projectile-rails-expand-snippet nil)
 (yas-global-mode))

(Before
 ;; Ecukes runs the background of a feature even when it runs none of its
 ;; scenarios, and then runs no After.
 (projectile-rails-test-kill-buffers)
 (projectile-rails-test-reset-app)
 (switch-to-buffer "*scratch*")
 (cd projectile-rails-test-app-path)
 (when (f-exists? projectile-rails-test-spring-pid-file)
   (f-delete projectile-rails-test-spring-pid-file))
 (setq projectile-rails-zeus-sock nil)
 (setenv "ZEUSSOCK" nil))

(After
 (yas-exit-all-snippets)
 (auto-insert-mode -1)
 (projectile-rails-test-kill-buffers))

(Teardown
 ;;todo: come up with something that works
 ;;some scenario is hanging when spring executable is present
 (start-process-shell-command "spring" nil "spring stop")
 (delete-directory projectile-rails-test-app-path t))

(After "@generator-question"
       (setq projectile-rails-custom-generate-command nil))

(After "@custom-snippets"
       (custom-reevaluate-setting 'projectile-rails-snippets))

(After "@no-yasnippet"
       (remove-hook 'yas-dont-activate-functions #'always))

(After "@rake-question"
       (setenv "PATH" (s-chop-prefix (concat projectile-rails-test-app-path "tmp/bin/" path-separator) (getenv "PATH"))))

(After "@rake-password"
       (setq-default comint-password-function nil))
