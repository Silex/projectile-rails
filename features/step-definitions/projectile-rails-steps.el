(When "^I open the app file \"\\(.+\\)\""
      (lambda (filename)
        (find-file (concat projectile-rails-test-app-path "/" filename))))

(When "^I open the file \"\\(.+\\)\""
      (lambda (filename) (find-file (concat projectile-rails-root-path "/" filename))))

(When "^I turn on projectile-rails-mode"
      (lambda ()
        (projectile-rails-on)))

(When "^I turn off projectile-rails-mode"
      (lambda ()
        (projectile-rails-off)))

(When "^I turn on auto-insert-mode$"
      (lambda ()
        (auto-insert-mode)
        (setq auto-insert-query nil)))

(When "^I run command \"\\(.+\\)\" \\(?:selecting\\|inputting\\) \"\\(.+\\)\"$"
      (lambda (command argument)
        (When "I start an action chain")
        (When "I press \"M-x\"")
        (And (s-lex-format "I type \"${command}\""))
        (When "I press \"RET\"")
        (And (s-lex-format "I type \"${argument}\""))
        (And "I execute the action chain")))


(When "^I run projectile-rails-destroy inputting \"\\(.+\\)\" and selecting \"\\(.+\\)\""
      (lambda (partial-input selection)
        (When "I start an action chain")
        (When "I press \"M-x\"")
        (And "I type \"projectile-rails-destroy\"")
        (When "I press \"<return>\"")
        (And (s-lex-format "I type \"${partial-input}\""))
        (When "I press \"<tab>\"")
        (And (s-lex-format "I type \"${selection}\""))
        (When "I press \"<return>\"")
        (And "I execute the action chain")))

(When "^I run projectile-rails-generate inputting \"\\(.+\\)\" and the name \"\\(.+\\)\""
      (lambda (partial-input name)
        (When "I start an action chain")
        (When "I press \"M-x\"")
        (And "I type \"projectile-rails-generate\"")
        (When "I press \"<return>\"")
        (And (s-lex-format "I type \"${partial-input}\""))
        (When "I press \"<tab>\"")
        (And (s-lex-format "I type \"${name}\""))
        (When "I press \"<return>\"")
        (When "I execute the action chain")))


(When "^I run command \"\\(.+\\)\" \\(?:selecting\\|inputting\\) \"\\(.+\\)\" and confirm$"
      (lambda (command argument)
        (When "I start an action chain")
        (When "I press \"M-x\"")
        (And (s-lex-format "I type \"${command}\""))
        (When "I press \"RET\"")
        (And (s-lex-format "I type \"${argument}\""))
        (When "I press \"RET\"")
        (And (s-lex-format "I type \"yes\""))
        (And "I execute the action chain")))

(When "^I force font lock refresh"
      (lambda()
        (font-lock-fontify-buffer)))

(Given "^I turn on snippet expansion"
       (lambda ()
         (setq projectile-rails-expand-snippet t)
         (setq projectile-rails-expand-snippet-with-magic-comment t)))

(Given "^I turn off snippet expansion"
       (lambda ()
         (setq projectile-rails-expand-snippet nil)))

(Given "^jobs have a snippet nested in modules$"
       (lambda ()
         (add-to-list 'projectile-rails-snippets
                      '("/app/jobs/\\(.+\\)\\.rb\\'" . (lambda (name)
                                                         (projectile-rails-nested-snippet "class %s < ApplicationJob" name))))))

(Given "^I turn off adding keywords"
       (lambda ()
         (setq projectile-rails-add-keywords nil)))

(When "^I run \"\\(.+\\)\""
      (lambda (command)
        (When "I start an action chain")
        (When "I press \"M-x\"")
        (And (s-lex-format "I type \"${command}\""))
        (And "I execute the action chain")))

(When "^I sleep for \\([0-9]+\\) seconds"
      (lambda(seconds) (sit-for (string-to-int seconds))))

(Given "^spring is running"
       (lambda ()
         (f-touch projectile-rails-test-spring-pid-file)))

(Given "^zeus is running with the default location for the socket file"
       (lambda ()
         (f-touch projectile-rails-test-zeus-pid-file)))

(Given "^zeus is running with the non-default location for the socket file"
       (lambda ()
         (let ((sock-file (concat projectile-rails-test-zeus-pid-file "s")))
           (setenv "ZEUSSOCK" sock-file)
           (f-touch sock-file))))

(Given "the cache file with projectile-rails task exists"
       (lambda ()
         (with-temp-file projectile-rails-test-rake-cache-file
           (insert "rake projectile-rails #a test task\n"))))

(Then "^running \"\\(.+\\)\" should fail with \"\\(.+\\)\"$"
      (lambda (command message)
        (should (string-match-p (regexp-quote message)
                                (cadr (should-error (call-interactively (intern command)) :type 'user-error))))))

(Then "^projectile-rails should be turned on"
      (lambda ()
        (should projectile-rails-mode)))

(Then "^projectile-rails should not be turned on"
      (lambda () (should-not projectile-rails-mode)))

(Then "^I am in file \"\\(.+\\)\""
      (lambda (filename)
        (should (string-match-p (s-lex-format "${filename}$") (buffer-file-name)))))

(Then "^I should see \"\\(.+\\)\" font locked"
      (lambda (keyword)
        (When (s-lex-format "I go to word \"${keyword}\""))
        (should (equal (get-text-property (+ (point) 1) 'face) 'projectile-rails-keyword-face))))

(Then "^disregarding whitespaces I should see:"
      (lambda (expected)
        (let ((actual (replace-regexp-in-string "[\s\n]" "" (buffer-string)))
              (expected (replace-regexp-in-string "[\s\n]" "" expected))
              (message "Expected\n%s\nto be part of:\n%s"))
          (cl-assert (s-contains? expected actual) nil message expected actual))))

(Then "^I should not see \"\\(.+\\)\" font locked"
      (lambda (keyword)
        (When (s-lex-format "I go to word \"${keyword}\""))
        (should (not (equal (get-text-property (+ (point) 1) 'face) 'projectile-rails-keyword-face)))))

(Then "^the buffer is auto reverting"
      (lambda ()
        (should (and auto-revert-tail-mode (not auto-revert-verbose)))))

(And "I exit the snippets"
     (lambda ()
       (yas-exit-all-snippets)))

(Then "^I am in a dired buffer \"\\(.+\\)\""
      (lambda (name)
        (should (string=
                 (dired-current-directory)
                 (projectile-rails-expand-root name)))))

(And "I wait for \\([0-9]+\\) seconds"
     (lambda (seconds)
       (sit-for (string-to-int seconds))))

(And "I print the buffer content"
     (lambda ()
       (print (buffer-string))))

(And "I clear the buffer and insert:"
     (lambda (content)
       (When "I clear the buffer")
       (When "I insert:" content)))

(When "I set read-only to false"
      (lambda ()
        (read-only-mode -1)))

(Then "I should be at line \\([0-9]+\\)"
      (lambda (line)
        (should (= (count-lines 1 (point)) (string-to-int line)))))

(When "I simulate running server with output:"
      (lambda (output)
        (When "I run \"projectile-rails-server\"")
        (And "I switch to buffer \"*projectile-rails-server*\"")
        (And "I set read-only to false")
        (When "I clear the buffer")
        (compilation-filter (get-buffer-process (current-buffer)) output)))

(When "I simulate generating \"\\(.*\\)\" with output:"
      (lambda (arg output)
        (When (s-lex-format "I run command \"projectile-rails-generate\" inputting \"${arg}\""))
        (And "I switch to buffer \"*projectile-rails-generate*\"")
        (And "I set read-only to false")
        (When "I clear the buffer")
        (compilation-filter (get-buffer-process (current-buffer)) output)
        (run-hook-with-args 'compilation-finish-functions (current-buffer) "")))

(Given "^the generator asks whether to overwrite \"\\(.+\\)\"$"
       (lambda (filepath)
         (let ((script (concat projectile-rails-test-app-path "tmp/generator")))
           (f-write-text (format "printf '    conflict  %s\\n  Overwrite? [Yn] '
read answer
echo \"answer: $answer.\"
" filepath)
                         'utf-8 script)
           (setq projectile-rails-custom-generate-command (concat "sh " script)))))

(Given "^rake asks whether to drop the database$"
       (lambda ()
         (projectile-rails-test-create-fake-bundle "printf 'Drop the database? [Yn] '
read answer
echo \"answer: $answer.\"
echo 'config/routes.rb:1: warning: unused'
")))

(Given "^rake asks for a password, which is \"\\(.+\\)\"$"
       (lambda (password)
         (projectile-rails-test-create-fake-bundle "printf 'Password: '
read password
echo \"$password\" | tr a-z A-Z
")
         (setq-default comint-password-function `(lambda (_prompt) ,password))))

(When "^I wait for the task to finish$"
      (lambda ()
        (let ((process (get-buffer-process (current-buffer))))
          (with-timeout (5 (error "The process did not finish: %s" (buffer-string)))
            (while (get-buffer-process (current-buffer))
              (accept-process-output process 0.1))))))

(When "^I answer \"\\(.+\\)\" to the \\(?:generator\\|task\\)$"
      (lambda (answer)
        (let ((process (get-buffer-process (current-buffer))))
          (with-timeout (5 (error "The process did not ask: %s" (buffer-string)))
            (while (not (string-match-p "\\? \\[Yn\\]" (buffer-string)))
              (accept-process-output process 0.1)))
          (execute-kbd-macro (vconcat answer (kbd "RET")))
          (with-timeout (5 (error "The process got no answer: %s" (buffer-string)))
            ;; The buffer loses its process once all the output is read, which
            ;; can be after the process exits.
            (while (get-buffer-process (current-buffer))
              (accept-process-output process 0.1))))))

(Given "\\(?:directory\\|file\\) \"\\(.*\\)\" exists"
       (lambda (filepath)
         (projectile-rails-test-touch-file filepath)))

(Given "there is foo gem in directory \"\\(.+\\)\""
       (lambda (dir)
         (projectile-rails-test-create-foo-gem dir)))

(Given "I save the buffer"
       (lambda ()
         (save-buffer)))

(Then "^key \"\\(.+\\)\" should be mapped to \"\\(.+\\)\"$"
      (lambda (key command)
        (should (equal (key-binding (kbd key)) (intern command)))))

(And "I debug"
     (lambda ()
       (print (buffer-string))))

(And "^I set \\(.+\\) to \"\\(.+\\)\"$"
     "Set some variable."
     (lambda (var val)
       (set (intern var) val)))

(And "^I nilify \\(.+\\)$"
     "Set some variable to nil."
     (lambda (var)
       (set (intern var) nil)
       (print "nilify")
       (print projectile-rails-custom-generate-command)))
