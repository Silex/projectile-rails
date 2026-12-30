;;; projectile-rails.el --- Minor mode for Rails projects based on projectile-mode -*- lexical-binding: t; -*-

;; Copyright (C) 2013 Adam Sokolnicki

;; Author:            Adam Sokolnicki <adam.sokolnicki@gmail.com>
;; URL:               https://github.com/Silex/projectile-rails
;; Version:           0.22.0
;; Keywords:          rails, tools, projectile
;; Package-Requires:  ((emacs "28.1") (projectile "2.4.0") (inflections "1.1") (inf-ruby "2.8.0") (f "0.13.0") (rake "0.3.2") (dash "2.18.1"))

;; This file is NOT part of GNU Emacs.

;;; License:

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation; either version 3, or (at your option)
;; any later version.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs; see the file COPYING.  If not, write to the
;; Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
;; Boston, MA 02110-1301, USA.

;;; Commentary:
;;
;; To start it for the rails projects:
;;
;;    (projectile-rails-global-mode)
;;
;;; Code:

(require 'cl-lib)
(require 'projectile)
(require 'autoinsert)
(require 'inf-ruby)
(require 'ruby-mode)
(require 'inflections)
(require 'f)
(require 'rake)
(require 'json)
(require 'comint)

(declare-function sql-comint "sql")
(declare-function sql-get-product-feature "sql")
(declare-function sql-set-product-feature "sql")
(declare-function yas-expand-snippet "ext:yasnippet")

(defgroup projectile-rails nil
  "Rails mode based on projectile."
  :prefix "projectile-rails-"
  :group 'projectile)

(defcustom projectile-rails-controller-keywords
  '("logger" "polymorphic_path" "polymorphic_url" "mail" "render" "attachments"
    "default" "helper" "helper_attr" "helper_method" "layout" "url_for"
    "serialize" "exempt_from_layout" "filter_parameter_logging" "hide_action"
    "cache_sweeper" "protect_from_forgery" "caches_page" "cache_page"
    "caches_action" "expire_page" "expire_action" "rescue_from" "params"
    "request" "response" "session" "flash" "head" "redirect_to" "redirect_back"
    "render_to_string" "respond_with" "before_filter" "append_before_filter"
    "before_action" "append_before_action"
    "prepend_before_filter" "after_filter" "append_after_filter"
    "prepend_after_filter" "around_filter" "append_around_filter"
    "prepend_around_filter" "skip_before_filter" "skip_after_filter" "skip_filter"
    "prepend_before_action" "after_action" "append_after_action"
    "prepend_after_action" "around_action" "append_around_action"
    "prepend_around_action" "skip_before_action" "skip_after_action" "skip_action")
  "List of keywords to highlight for controllers."
  :group 'projectile-rails
  :type '(repeat string))

(defcustom projectile-rails-migration-keywords
  '("create_table" "change_table" "drop_table" "rename_table" "add_column"
    "rename_column" "change_column" "change_column_default" "change_column_null"
    "remove_column" "add_index" "remove_index" "rename_index" "execute"
    "add_timestamps" "remove_timestamps" "add_foreign_key" "remove_foreign_key"
    "add_reference" "remove_reference" "add_belongs_to" "remove_belongs_to"
    "transaction" "reversible" "revert" "announce")
  "List of keywords to highlight for migrations."
  :group 'projectile-rails
  :type '(repeat string))

(defcustom projectile-rails-model-keywords
  '("default_scope" "named_scope" "scope" "serialize" "belongs_to" "has_one"
    "has_many" "has_and_belongs_to_many" "composed_of" "accepts_nested_attributes_for"
    "before_create" "before_destroy" "before_save" "before_update" "before_validation"
    "before_validation_on_create" "before_validation_on_update" "after_create"
    "after_destroy" "after_save" "after_update" "after_validation"
    "after_validation_on_create" "after_validation_on_update" "around_create"
    "around_destroy" "around_save" "around_update" "after_commit" "after_find"
    "after_initialize" "after_rollback" "after_touch" "attr_accessible"
    "attr_protected" "attr_readonly" "validates" "validate" "validate_on_create"
    "validate_on_update" "validates_acceptance_of" "validates_associated"
    "validates_confirmation_of" "validates_each" "validates_exclusion_of"
    "validates_format_of" "validates_inclusion_of" "validates_length_of"
    "validates_numericality_of" "validates_presence_of" "validates_size_of"
    "validates_existence_of" "validates_uniqueness_of" "validates_with"
    "enum" "after_create_commit" "after_update_commit" "after_destroy_commit"
    "after_save_commit" "attribute" "delegated_type" "encrypts" "generates_token_for"
    "has_many_attached" "has_one_attached" "has_rich_text" "has_secure_password"
    "has_secure_token" "normalizes" "store" "store_accessor"
    "validates_absence_of" "validates_comparison_of")
  "List of keywords to highlight for models."
  :group 'projectile-rails
  :type '(repeat string))

(defcustom projectile-rails-active-support-keywords
  '("alias_attribute" "with_options" "delegate")
  "List of keywords to highlight for all `projectile-rails-mode' buffers."
  :group 'projectile-rails
  :type '(repeat string))

(defvar projectile-rails-keyword-face 'projectile-rails-keyword-face
  "Face name to use for keywords.")

(defface projectile-rails-keyword-face '((t :inherit font-lock-keyword-face))
  "Face to be used for higlighting the rails keywords."
  :group 'projectile-rails)

(defcustom projectile-rails-views-re
  (concat "\\."
          (regexp-opt '("html" "erb" "haml" "slim"
                        "js" "coffee" "ts"
                        "css" "scss" "less"
                        "json" "builder" "jbuilder" "rabl")))
  "Regexp for filtering for view files."
  :group 'projectile-rails
  :type 'regexp)

(defcustom projectile-rails-javascript-re
  "\\.\\(?:js\\(?:\\.\\(?:coffee\\|ts\\)\\)?\\|jsx\\|coffee\\|tsx?\\)\\'"
  "Regexp for filtering for Javascript/altJS files."
  :group 'projectile-rails
  :type 'regexp)

(defcustom projectile-rails-stylesheet-re
  "\\.\\(?:css\\(?:\\.\\(?:scss\\|sass\\|less\\)\\)?\\|scss\\|sass\\|less\\)\\'"
  "Regexp for filtering for stylesheet files."
  :group 'projectile-rails
  :type 'regexp)

(defcustom projectile-rails-generate-filepath-re
  "^\\s-+\\(?:create\\|exist\\|identical\\|conflict\\|force\\|skip\\)\\s-+\\(.+\\)$"
  "The regex used to find file paths in `projectile-rails-generate-mode'."
  :group 'projectile-rails
  :type 'regexp)

(defcustom projectile-rails-javascript-dirs
  '("app/assets/javascripts/" "lib/assets/javascripts/" "public/javascripts/" "app/javascript/")
  "The list of directories to look for the javascript files in."
  :group 'projectile-rails
  :type '(repeat string))

(defcustom projectile-rails-component-dir "app/javascript/"
  "The directory to look for javascript component files in."
  :group 'projectile-rails
  :type 'string)

(defcustom projectile-rails-stylesheet-dirs
  '("app/assets/stylesheets/" "lib/assets/stylesheets/" "public/stylesheets/")
  "The list of directories to look for the stylesheet files in."
  :group 'projectile-rails
  :type '(repeat string))

(defcustom projectile-rails-expand-snippet t
  "Automatically expand snippets in new buffers.
If not nil, function `auto-insert' will expand snippets
in the newly created buffers."
  :group 'projectile-rails
  :type 'boolean)

(defcustom projectile-rails-add-keywords t
  "If not nil the rails keywords will be font locked in the mode's bufffers."
  :group 'projectile-rails
  :type 'boolean)

(defcustom projectile-rails-keymap-prefix nil
  "Keymap prefix for `projectile-rails-mode'."
  :group 'projectile-rails
  :type 'string)

(make-obsolete-variable 'projectile-rails-keymap-prefix "Use (define-key projectile-rails-mode-map (kbd ...) 'projectile-rails-command-map) instead." "0.20.0")

(defcustom projectile-rails-server-mode-ansi-colors t
  "If not nil `projectile-rails-server-mode' will apply ansi colors in its buffer."
  :group 'projectile-rails
  :type 'boolean)

(defcustom projectile-rails-discover-bind "s-r"
  "The :bind option that will be passed `discover-add-context-menu' if available."
  :group 'projectile-rails
  :type 'string)

(defcustom projectile-rails-vanilla-command "bundle exec rails"
  "The command for rails."
  :group 'projectile-rails
  :type 'string)

(defcustom projectile-rails-spring-command "bundle exec spring"
  "The command for spring."
  :group 'projectile-rails
  :type 'string)

(defcustom projectile-rails-zeus-command "zeus"
  "The command for zeus."
  :group 'projectile-rails
  :type 'string)

(defcustom projectile-rails-root-file "Gemfile"
  "The file that is used to identify rails root."
  :group 'projectile-rails
  :type 'string)

(define-obsolete-variable-alias 'projectile-rails-verify-root-file 'projectile-rails-verify-root-files "0.20.0")

(defcustom projectile-rails-verify-root-files '("config/routes.rb" "config/environment.rb")
  "The list of files that is used to verify rails root directory.
When any of the files are found it means that this is a rails app."
  :group 'projectile-rails
  :type '(repeat string))

(defcustom projectile-rails-custom-console-command nil
  "Override the shell command used to run the rails console.
When set, this command will be used instead of a preloader."
  :group 'projectile-rails
  :type '(choice (const :tag "Default" nil) string))

(defcustom projectile-rails-custom-dbconsole-command nil
  "Override the shell command used to run rails dbconsole.
When set, this command will be used instead of a preloader.
It gets the chosen environment as a last argument, like \"-e test\"."
  :group 'projectile-rails
  :type '(choice (const :tag "Default" nil) string))

(defcustom projectile-rails-custom-server-command nil
  "Override the shell command used to run rails server.
When set, this command will be used instead of a preloader."
  :group 'projectile-rails
  :type '(choice (const :tag "Default" nil) string))

(defcustom projectile-rails-custom-generate-command nil
  "Override the shell command used to run rails generate.
When set, this command will be used instead of a preloader."
  :group 'projectile-rails
  :type '(choice (const :tag "Default" nil) string))

(defcustom projectile-rails-custom-destroy-command nil
  "Override the shell command used to run rails destroy.
When set, this command will be used instead of a preloader."
  :group 'projectile-rails
  :type '(choice (const :tag "Default" nil) string))

(defcustom projectile-rails-expand-snippet-with-magic-comment nil
  "Declare frozen string literals in every new ruby file.
When t, the new file snippets will be expanded with the magic comment
\"# frozen_string_literal: true\"."
  :group 'projectile-rails
  :type 'boolean)

(defcustom projectile-rails-snippets
  '(("/app/[^/]+/concerns/\\(.+\\)\\.rb\\'" . "module %s\n  extend ActiveSupport::Concern\n  $0\nend")
    ("/app/controllers/\\(.+\\)\\.rb\\'" . "class %s < ${1:ApplicationController}\n$2\nend")
    ("/app/jobs/\\(.+\\)\\.rb\\'" . "class %s < ${1:ApplicationJob}\n$2\nend")
    ("/spec/[^/]+/\\(.+\\)_spec\\.rb\\'" . "require '${1:rails_helper}'\n\nRSpec.describe %s do\n  $0\nend")
    ("/app/models/\\(.+\\)\\.rb\\'" . projectile-rails--snippet-for-model)
    ("/app/helpers/\\(.+\\)_helper\\.rb\\'" . "module %sHelper\n$1\nend")
    ("/lib/\\(.+\\)\\.rb\\'" . projectile-rails--snippet-for-lib)
    ("/app/[^/]+/\\(.+\\)\\.rb\\'" . projectile-rails--snippet-for-class))
  "Snippets inserted in new ruby files, as a list of (REGEXP . SNIPPET).

The first entry whose REGEXP matches the path of the file is used.
The path is relative to the root of the project and starts with a
slash. The first group of REGEXP is the part of the path that names
the constant, for example \"foo/bar\".

SNIPPET is either a string in the yasnippet format, in which every
\"%s\" is replaced with the constant (\"Foo::Bar\"), or a function called
with the first group of REGEXP. The function returns the snippet, or
nil to leave the file empty.

See `projectile-rails-nested-snippet' to put the constant inside its
modules."
  :group 'projectile-rails
  :type '(alist :key-type regexp :value-type (choice string function)))

(defcustom projectile-rails-compilation-buffer-maximum-size 500
  "Limit the size of the buffer used for rails server output.
The maximum size (in lines) of the compilation buffer used by
`projectile-rails-server'."
  :group 'projectile-rails
  :type 'integer)

(defvar projectile-rails-extracted-region-snippet
  '(("erb"  . "<%%= render '%s' %%>")
    ("haml" . "= render '%s'")
    ("slim" . "= render '%s'")
    ("jbuilder" . "json.partial! '%s'"))
  "A template used to insert text after extracting a region.")

(defvar projectile-rails-server-buffer-name "*projectile-rails-server*")

(defvar projectile-rails-fixture-dirs
  '("test/fixtures/" "test/factories/" "test/fabricators/"
    "spec/fixtures/" "spec/factories/" "spec/fabricators/"))

(defvar-local projectile-rails-zeus-sock nil
  "The path to the Zeus socket file.")

(defvar projectile-rails-generators
  '(("assets" (("app/assets/" "\\(?:stylesheets\\|javascripts\\)/\\(.+?\\)\\..+$")))
    ("controller" (("app/controllers/" "\\(.+\\)_controller\\.rb$")))
    ("generator" (("lib/generators/" "\\(.+\\)/[^/]+_generator\\.rb$")))
    ("helper" (("app/helpers/" "\\(.+\\)_helper\\.rb$")))
    ("integration_test" (("test/integration/" "\\(.+\\)_test\\.rb$")))
    ("job" (("app/jobs/" "\\(.+\\)_job\\.rb$")))
    ("mailer" (("app/mailers/" "\\(.+\\)\\.rb$")))
    ("migration" (("db/migrate/" "[0-9]+_\\(.+\\)\\.rb$")))
    ("model" (("app/models/" "\\(.+\\)\\.rb$")))
    ("resource" (("app/models/" "\\(.+\\)\\.rb$")))
    ("scaffold" (("app/models/" "\\(.+\\)\\.rb$")))
    ("task" (("lib/tasks/" "\\(.+\\)\\.rake$"))))
  "The generators, as a list of (NAME ((DIR RE))).
RE matches the files of the generator, relative to DIR. Its first group
is the name that was given to the generator.")

(defun projectile-rails--command (&rest cases)
  "Check for the presence of pre-loaders and return corresponding value.

CASES is a plist with props being :spring, :zeus or :vanilla.
Each corresponds to a preloader (:vanilla means no preloader).
If a preloader is running the value for the given prop is returned."
  (let ((custom-command (plist-get cases :custom)))
    (cond
     (custom-command
      (projectile-rails--ensure-suffix custom-command " "))
     ((projectile-rails-spring-p)
      (plist-get cases :spring))
     ((projectile-rails-zeus-p)
      (plist-get cases :zeus))
     (t
      (plist-get cases :vanilla)))))

(defalias 'projectile-rails-with-preloader 'projectile-rails--command)

(defun projectile-rails--rails-command (subcommand custom-command)
  "Return the shell command that runs the rails SUBCOMMAND.
It is CUSTOM-COMMAND unless that is nil."
  (projectile-rails--command
   :custom custom-command
   :spring (concat projectile-rails-spring-command " rails " subcommand)
   :zeus (concat projectile-rails-zeus-command " " subcommand)
   :vanilla (concat projectile-rails-vanilla-command " " subcommand)))

(defmacro projectile-rails-with-root (body-form)
  "Run BODY-FORM within DEFAULT-DIRECTORY set to `projectile-rails-root'.
Signal a `user-error' outside a Rails application."
  `(let ((default-directory (or (projectile-rails-root) (user-error "Not in a Rails application"))))
     ,body-form))

(defmacro projectile-rails-find-current-resource (dir re fallback)
  "RE will be the argument to `s-lex-format'.

The bound variables are \"singular\" and \"plural\".
Argument DIR is the directory to which the search should be narrowed, or
a list of directories."
  `(let* ((dirs (-list ,dir))
          (choices (cl-loop for singular in (projectile-rails--current-singular-names)
                            for plural = (inflection-pluralize-string singular)
                            for re = (s-lex-format ,re)
                            for choices = (projectile-rails-choices (--map (list it re) dirs))
                            do (ignore plural) ;; RE may use only SINGULAR
                            unless (hash-table-empty-p choices) return choices))
          (files (and choices (projectile-rails-hash-keys choices))))
     (if (eq files ())
         (funcall ,fallback)
       (projectile-rails-goto-file
        (if (= (length files) 1)
            (gethash (-first-item files) choices)
          (projectile-rails--choose-file-or-new choices files dirs))
        t))))

(defun projectile-rails--ensure-chosen (choice)
  "Return CHOICE, the answer to a prompt for a file.
Signal a `user-error' when it is empty."
  (if (string-empty-p choice)
      (user-error "No file chosen")
    choice))

(defun projectile-rails--choose-file-or-new (choices files dirs)
  "Choose filename from FILES, or create new file from CHOICES in DIRS."
  (let ((choice (projectile-rails--ensure-chosen (projectile-completing-read "Which exactly: " files))))
    (or (gethash choice choices)
        (projectile-rails--new-file-path choice choices files dirs))))

(defun projectile-rails--new-file-path (name choices files dirs)
  "Return the path of a new file called NAME.
CHOICES maps FILES to their paths. A NAME in the directory of one of
FILES goes there, and any other is relative to the same directory as the
first of FILES: the one of DIRS where it was found, or the sub-directory
that the names leave out. It gets the end that CHOICES leave out, such as
\"_controller.rb\", unless it has an extension."
  (let* ((same-dir (--first (equal (file-name-directory it) (file-name-directory name)) files))
         (sibling (or same-dir (-first-item files)))
         (path (gethash sibling choices))
         (suffix (if (equal sibling path) ;; a whole path leaves nothing out
                     (file-name-extension path t)
                   (substring (file-name-nondirectory path) (length (file-name-nondirectory sibling)))))
         (dir (--first (string-prefix-p it path) dirs))
         (bases (--filter (string-prefix-p dir it)
                          (--map (s-chop-suffix (or (file-name-directory it) "") (file-name-directory (gethash it choices))) files)))
         (base (--max-by (> (length it) (length other)) (cons dir bases))))
    (concat (if same-dir (concat (file-name-directory path) (file-name-nondirectory name)) (concat base name))
            (unless (file-name-extension name) suffix))))

(defconst projectile-rails--spring-environment-command
  "ruby -rtmpdir -e 'print [RUBY_VERSION, ENV[%q(XDG_RUNTIME_DIR)] || Dir.tmpdir, Process.uid].join(10.chr)'"
  "Shell command that prints what the path of the pid file of Spring depends on.")

(defun projectile-rails-spring-p ()
  "Return t if spring is running, on the host where the application is."
  (let* ((root (directory-file-name (projectile-rails-root)))
         (local-root (file-local-name root)))
    (or
     ;; Older versions
     (file-exists-p (format "%s/tmp/spring/spring.pid" root))
     ;; 0.9.2+
     (file-exists-p (expand-file-name (format "spring/%s.pid" (md5 local-root)) (temporary-file-directory)))
     ;; 1.2.0+
     (pcase (split-string (shell-command-to-string projectile-rails--spring-environment-command) "\n")
       (`(,ruby-version ,directory ,uid)
        (let ((application-id (md5 (concat ruby-version local-root))))
          (--any-p (file-exists-p (concat (file-remote-p root) directory it))
                   (list (format "/spring/%s.pid" application-id)
                         ;; 1.5.0+
                         (format "/spring-%s/%s.pid" uid application-id)))))))))

(defun projectile-rails-zeus-p ()
  "Return t if zeus is running."
  (unless projectile-rails-zeus-sock
    (setq
     projectile-rails-zeus-sock
     (or (getenv "ZEUSSOCK") (projectile-rails-expand-root ".zeus.sock"))))
  (file-exists-p projectile-rails-zeus-sock))

(defun projectile-rails-highlight-keywords (keywords)
  "Highlight the passed KEYWORDS in current buffer.
A word before a single colon is the key of a hash, not a keyword."
  (let ((re (concat "\\(^\\|[^_:.@$]\\|\\.\\.\\)\\b" (regexp-opt keywords t) "\\_>")))
    (font-lock-add-keywords
     nil
     (list (list
            (lambda (limit)
              (cl-loop while (re-search-forward re limit t)
                       thereis (not (looking-at-p ":\\(?:[^:]\\|$\\)"))))
            (list 2 'projectile-rails-keyword-face))))))

(defun projectile-rails-add-keywords-for-file-type ()
  "Apply extra font lock keywords specific to models, controllers etc."
  (cl-loop for (re keywords) in `(("_controller\\.rb$"   ,projectile-rails-controller-keywords)
                               ("app/models/.+\\.rb$" ,projectile-rails-model-keywords)
                               ("db/migrate/.+\\.rb$" ,projectile-rails-migration-keywords))
        do (when (and (buffer-file-name) (string-match-p re (buffer-file-name)))
             (projectile-rails-highlight-keywords
              (append keywords projectile-rails-active-support-keywords)))))

(defun projectile-rails-dir-files (directory)
  "Return the files in DIRECTORY and in its sub-directories, if it exists.

Files are returned as relative paths to DIRECTORY. This function
was created to handle the case when rails is inside a
subdirectory. `projectile-dir-files' does the right thing nowadays,
but it signals an error when DIRECTORY does not exist."
  (when (file-directory-p directory)
    (projectile-dir-files directory)))

(defun projectile-rails-choices (dirs)
  "Use `projectile-rails-dir-files' function to find files in directories.

The DIRS is list of lists consisting of a directory path and
regexp to filter files from that directory. Optional third
element can be present in the DIRS list. The third element will
be a prefix to be placed before the filename in the resulting
choice. Returns a hash table with keys being short
names (choices) and values being relative paths to the files.
Files that would have the same short name have their whole path instead."
  (let ((paths-by-name (make-hash-table :test 'equal))
        (choices (make-hash-table :test 'equal)))
    (cl-loop for (dir re prefix) in dirs do
          (cl-loop for file in (projectile-rails-dir-files (projectile-rails-expand-root dir)) do
                (when (string-match re file)
                  (cl-pushnew (concat dir file) (gethash (concat prefix (match-string 1 file)) paths-by-name) :test #'equal))))
    (maphash (lambda (name paths)
               (dolist (path (reverse paths))
                 (puthash (if (cdr paths) path name) path choices)))
             paths-by-name)
    choices))

(defun projectile-rails-hash-keys (hash)
  "Return the keys in HASH."
  (let (keys)
    (maphash (lambda (key _value) (push key keys)) hash)
    keys))

(defmacro projectile-rails-find-resource (prompt dirs &optional newfile-template newfile-extension)
  "Presents files from DIRS with PROMPT to the user.
Uses `projectile-completing-read'.

If users chooses a non existant file and NEWFILE-TEMPLATE is not nil
it will use that variable to interpolate the name for the new file.
NEWFILE-TEMPLATE will be the argument for `s-lex-format'.
The bound variable is \"filename\". NEWFILE-EXTENSION is added to a name
that no regexp of DIRS matches."
  `(let* ((dirs ,dirs)
          (choices (projectile-rails-choices dirs)))
     (projectile-completing-read
      ,prompt
      (projectile-rails-hash-keys choices)
      :action (lambda (c)
                (let* ((filename (projectile-rails--ensure-chosen c)) ;; so `s-lex-format' can interpolate FILENAME
                       (filepath (gethash filename choices)))
                  (if filepath
                      (projectile-rails-goto-file filepath)
                    (when ,newfile-template
                      (projectile-rails-goto-file
                       (concat (s-lex-format ,newfile-template)
                               (unless (--any-p (string-match-p (cadr it) filename) dirs) ,newfile-extension))
                       t))))))))

(defun projectile-rails-find-model ()
  "Find a model."
  (interactive)
  (projectile-rails-find-resource
   "model: "
   '(("app/models/" "\\(.+\\)\\.rb$"))
   "app/models/${filename}.rb"))

(defun projectile-rails-find-controller ()
  "Find a controller."
  (interactive)
  (projectile-rails-find-resource
   "controller: "
   '(("app/controllers/" "\\(.+?\\)\\(_controller\\)?\\.rb$"))
   "app/controllers/${filename}_controller.rb"))

(defun projectile-rails-find-serializer ()
  "Find a serializer."
  (interactive)
  (projectile-rails-find-resource
   "serializer: "
   '(("app/serializers/" "\\(.+\\)_serializer\\.rb$"))
   "app/serializers/${filename}_serializer.rb"))

(defun projectile-rails-find-view ()
  "Find a template or a partial."
  (interactive)
  (projectile-rails-find-resource
   "view: "
   `(("app/views/" ,(concat "\\(.+\\)" projectile-rails-views-re)))
   "app/views/${filename}"))

(defun projectile-rails-find-layout ()
  "Find a layout file."
  (interactive)
  (projectile-rails-find-resource
   "layout: "
   `(("app/views/layouts/" ,(concat "\\(.+\\)" projectile-rails-views-re)))
   "app/views/layouts/${filename}"))

(defun projectile-rails-find-rake-task (arg)
  "Find a file where a task is defined.
ARG is passed straight to function `rake-find-task'."
  (interactive "P")
  (rake-find-task arg))

(defun projectile-rails-find-helper ()
  "Find a helper."
  (interactive)
  (projectile-rails-find-resource
   "helper: "
   '(("app/helpers/" "\\(.+\\)_helper\\.rb$"))
   "app/helpers/${filename}_helper.rb"))

(defun projectile-rails-find-lib ()
  "Find a file within lib directory."
  (interactive)
  (projectile-rails-find-resource
   "lib: "
   '(("lib/" "\\(.+\\)\\.rb$"))
   "lib/${filename}.rb"))

(defun projectile-rails-find-spec ()
  "Find a spec."
  (interactive)
  (projectile-rails-find-resource
   "spec: "
   '(("spec/" "\\(.+\\)_spec\\.rb$"))
   "spec/${filename}_spec.rb"))

(defun projectile-rails-find-test ()
  "Find a test."
  (interactive)
  (projectile-rails-find-resource
   "test: "
   '(("test/" "\\(.+\\)_test\\.rb$"))
   "test/${filename}_test.rb"))

(defun projectile-rails-find-fixture ()
  "Find a fixture file."
  (interactive)
  (projectile-rails-find-resource
   "fixture: "
   (--map (list it "\\(.+?\\)\\(?:_fabricator\\)?\\.\\(?:rb\\|yml\\)$")
          projectile-rails-fixture-dirs)))

(defun projectile-rails-find-feature ()
  "Find a feature file."
  (interactive)
  (projectile-rails-find-resource
   "feature: "
   '(("features/" "\\(.+\\)\\.feature$"))
   "features/${filename}.feature"))

(defun projectile-rails-find-migration ()
  "Find a migration."
  (interactive)
  (projectile-rails-find-resource "migration: " '(("db/migrate/" "\\(.+\\)\\.rb$"))))

(defun projectile-rails-find-javascript ()
  "Find a javascript file."
  (interactive)
  (projectile-rails-find-resource
   "javascript: "
   (--map (list it "\\(.+\\)\\.[^.]+$") projectile-rails-javascript-dirs)))

(defun projectile-rails-find-component ()
  "Find a javascript component."
  (interactive)
  (projectile-rails-find-resource
   "component: "
   `((,projectile-rails-component-dir "\\(.+\\.[^.]+\\)$"))))

(defun projectile-rails-find-stylesheet ()
  "Find a stylesheet file."
  (interactive)
  (projectile-rails-find-resource
   "stylesheet: "
   (--map (list it "\\(.+\\)\\.[^.]+$") projectile-rails-stylesheet-dirs)) )

(defun projectile-rails-find-initializer ()
  "Find an initializer file."
  (interactive)
  (projectile-rails-find-resource
   "initializer: "
   '(("config/initializers/" "\\(.+\\)\\.rb$"))
   "config/initializers/${filename}.rb"))

(defun projectile-rails-find-environment ()
  "Find an environment file."
  (interactive)
  (projectile-rails-find-resource
   "environment: "
   '(("config/" "\\(application\\|environment\\)\\.rb$")
     ("config/environments/" "\\(.+\\)\\.rb$" "environments/"))))

(defun projectile-rails-find-webpack ()
  "Find a webpack configuration."
  (interactive)
  (projectile-rails-find-resource
   "webpack config: "
   '(("config/webpack/" "\\(.+\\.[^.]+\\)$"))))

(defun projectile-rails-find-locale ()
  "Find a locale file."
  (interactive)
  (projectile-rails-find-resource
   "locale: "
   '(("config/locales/"
      "\\(.+\\)\\.\\(?:rb\\|yml\\)$"))
   "config/locales/${filename}"
   ".yml"))

(defun projectile-rails-find-mailer ()
  "Find a mailer."
  (interactive)
  (projectile-rails-find-resource
   "mailer: "
   '(("app/mailers/" "\\(.+\\)\\.rb$"))
   "app/mailers/${filename}.rb"))

(defun projectile-rails-find-validator ()
  "Find a validator."
  (interactive)
  (projectile-rails-find-resource
   "validator: "
   '(("app/validators/" "\\(.+?\\)\\(_validator\\)?\\.rb\\'"))
   "app/validators/${filename}_validator.rb"))

(defun projectile-rails-find-job ()
  "Find a job file."
  (interactive)
  (projectile-rails-find-resource
   "job: "
   '(("app/jobs/" "\\(.+?\\)\\(_job\\)?\\.rb\\'"))
   "app/jobs/${filename}_job.rb"))

(defun projectile-rails-find-current-model ()
  "Find a model for the current resource."
  (interactive)
  (projectile-rails-find-current-resource "app/models/"
                                          "^\\(\\(?:.+/\\)?${singular}\\)\\.rb$"
                                          'projectile-rails-find-model))

(defun projectile-rails-find-current-controller ()
  "Find a controller for the current resource."
  (interactive)
  (projectile-rails-find-current-resource "app/controllers/"
                                          "^\\(\\(?:.+/\\)?${plural}\\)_controller\\.rb$"
                                          'projectile-rails-find-controller))

(defun projectile-rails-find-current-serializer ()
  "Find a serializer for the current resource."
  (interactive)
  (projectile-rails-find-current-resource "app/serializers/"
                                          "^\\(\\(?:.+/\\)?${singular}\\)_serializer\\.rb$"
                                          'projectile-rails-find-serializer))

(defun projectile-rails-find-current-view ()
  "Find a template for the current resource."
  (interactive)
  (projectile-rails-find-current-resource "app/views/"
                                          "^\\(?:${plural}/\\(?1:.+\\)\\|\\(?1:.+/${plural}/.+\\)\\)$"
                                          'projectile-rails-find-view))

(defun projectile-rails-find-current-helper ()
  "Find a helper for the current resource."
  (interactive)
  (projectile-rails-find-current-resource "app/helpers/"
                                          "^\\(\\(?:.+/\\)?${plural}_helper\\)\\.rb$"
                                          'projectile-rails-find-helper))

(defun projectile-rails-find-current-javascript ()
  "Find a javascript for the current resource."
  (interactive)
  (projectile-rails-find-current-resource projectile-rails-javascript-dirs
                                          "^\\(\\(?:.+/\\)?${plural}\\)${projectile-rails-javascript-re}"
                                          'projectile-rails-find-javascript))

(defun projectile-rails-find-current-stylesheet ()
  "Find a stylesheet for the current resource."
  (interactive)
  (projectile-rails-find-current-resource "app/assets/stylesheets/"
                                          "^\\(\\(?:.+/\\)?${plural}\\)${projectile-rails-stylesheet-re}"
                                          'projectile-rails-find-stylesheet))

(defun projectile-rails-find-current-spec ()
  "Find a spec for the current resource."
  (interactive)
  (if (fboundp 'rspec-toggle-spec-and-target)
      (rspec-toggle-spec-and-target)
    (projectile-find-test-file)))

(defun projectile-rails-find-current-test ()
  "Find a test for the current resource."
  (interactive)
  (projectile-toggle-between-implementation-and-test))

(defun projectile-rails-find-current-fixture ()
  "Find a fixture for the current resource."
  (interactive)
  (projectile-rails-find-current-resource
   projectile-rails-fixture-dirs
   "^\\(\\(?:.+/\\)?\\(?:${singular}\\(?:_fabricator\\)?\\|${plural}\\)\\)\\.\\(?:yml\\|rb\\)$"
   'projectile-rails-find-fixture))

(defun projectile-rails-find-current-migration ()
  "Find a migration for the current resource."
  (interactive)
  (projectile-rails-find-current-resource "db/migrate/"
                                          "^\\([0-9]\\{14\\}.*_\\(?:${plural}\\|${singular}\\)\\(?:_.*\\)?\\)\\.rb$"
                                          'projectile-rails-find-migration))

(defcustom projectile-rails-resource-name-re-list
  `("/app/models/\\(?:.+/\\)?\\(.+\\)\\.rb\\'"
    "/app/controllers/\\(?:.+/\\)?\\(.+\\)_controller\\.rb\\'"
    "/app/views/\\(?:.+/\\)?\\([^/]+\\)/[^/]+\\'"
    "/app/helpers/\\(?:.+/\\)?\\(.+\\)_helper\\.rb\\'"
    "/app/serializers/\\(?:.+/\\)?\\(.+\\)_serializer\\.rb\\'"
    ,(concat "/app/\\(?:assets/javascripts\\|javascript\\)/\\(?:.+/\\)?\\(.+?\\)" projectile-rails-javascript-re)
    ,(concat "/app/assets/stylesheets/\\(?:.+/\\)?\\(.+?\\)" projectile-rails-stylesheet-re)
    "/db/migrate/.*create_\\(.+\\)\\.rb\\'"
    ;; Only in their directory: spec/models/print_job_spec.rb is the one of PrintJob
    ,(concat "/\\(?:spec\\|test\\)/\\(?:helpers\\|jobs\\|mailers\\|requests\\|routing\\|serializers\\)/\\(?:.+/\\)?"
             "\\([a-z0-9_]+\\)_\\(?:helper\\|job\\|mailer\\|request\\|routing\\|serializer\\)_\\(?:spec\\|test\\)\\.rb\\'")
    "/spec/.*/\\([a-z0-9_]+?\\)\\(?:_controller\\)?_spec\\.rb\\'"
    "/test/.*/\\([a-z0-9_]+?\\)\\(?:_controller\\)?_test\\.rb\\'"
    "/\\(?:test\\|spec\\)/\\(?:fixtures\\|factories\\|fabricators\\)/\\(?:.+/\\)?\\(.+?\\)\\(?:_fabricator\\)?\\.\\(?:yml\\|rb\\)\\'")
  "List of regexps for extracting a resource name from a buffer file name."
  :group 'projectile-rails
  :type '(repeat regexp))

(defun projectile-rails--written-resource-name ()
  "Return the resource name as the name of the currently visiting file has it."
  (let ((file-name (buffer-file-name)))
    (and file-name
         (cadr (--some (s-match it file-name) projectile-rails-resource-name-re-list)))))

(defun projectile-rails-current-resource-name ()
  "Return a resource name extracted from the name of the currently visiting file."
  (let ((name (projectile-rails--written-resource-name)))
    (and name
         (inflection-singularize-string name))))

(defun projectile-rails--current-singular-names ()
  "Return the names that the current resource can have, in the singular.
The second one is the name in the file, which can be singular already:
the inflections give bonu for bonus."
  (-uniq (-non-nil (list (projectile-rails-current-resource-name) (projectile-rails--written-resource-name)))))

(defun projectile-rails-list-entries (fun dir)
  "Call FUN on DIR being a relative directory within a rails project.

It is suspected that the result of FUN will be a list of filepaths.
Each filepath will have the path to the project discarded."
  (--map
   (substring it (length (concat (projectile-rails-root) dir)))
   (funcall fun (projectile-rails-expand-root dir))))

(defun projectile-rails-find-log ()
  "Find a log file.

The opened buffer will have `auto-revert-tail-mode' turned on."
  (interactive)
  (let ((logs-dir (cl-loop for dir in '("log/" "spec/dummy/log/" "test/dummy/log/")
                       when (projectile-rails--file-exists-p dir)
                       return dir)))

        (unless logs-dir
          (user-error "No log directory found"))

        ;;logs tend to not be under scm so do not resort to projectile-dir-files
        (find-file (projectile-rails-expand-root
                    (concat
                     logs-dir
                     (projectile-rails--ensure-chosen
                      (projectile-completing-read
                       "log: "
                       (projectile-rails-list-entries 'f-files logs-dir))))))
        (auto-revert-tail-mode +1)
        (setq-local auto-revert-verbose nil)
        (buffer-disable-undo)
        (projectile-rails-on)))

(defun projectile-rails-rake (arg)
  "Run a rake task.

ARG will be passed to `rake' interactive command.
The mode of the output buffer will be `projectile-rails-compilation-mode'."
  (interactive "P")
  (rake arg 'projectile-rails-compilation-mode))

(defvar projectile-rails-cache-data
  (make-hash-table :test 'equal)
  "A hash table that is used for caching information about the current project.")

(defun projectile-rails-cache-key (key)
  "Generate a cache key based on the current directory and the given KEY."
  (format "%s-%s" default-directory key))

(defun projectile-rails--rails-app-p (root)
  "Determine if the project at ROOT is a Rails project.
Returns t if any of the relative files in
`projectile-rails-verify-root-files' is found.
ROOT is used to expand the relative files."
  (--any-p
   (file-exists-p (expand-file-name it root))
   (-list projectile-rails-verify-root-files)))

(defun projectile-rails-root ()
  "Locate the root directory of the current Rails project.
Return the root directory if this file is a part of a
Rails application, else nil."
  (let* ((cache-key (projectile-rails-cache-key "root"))
         (cache-value (gethash cache-key projectile-rails-cache-data)))
    (or cache-value
        (ignore-errors
          (let ((root (projectile-locate-dominating-file default-directory projectile-rails-root-file)))
            (when (projectile-rails--rails-app-p root)
              (puthash cache-key root projectile-rails-cache-data)
              root))))))

(defun projectile-rails-root-relative-to-project-root ()
  "Return the Rails root directory relative to variable `projectile-project-root'."
  (let ((rails-root (file-truename (projectile-rails-root)))
        (project-root (projectile-project-root)))
    (if (string-equal rails-root project-root)
        ""
      (substring rails-root (length (f-common-parent (list rails-root project-root)))))))

(defun projectile-rails-expand-root (dir)
  "Like `projectile-expand-root' (expands DIR)
but consider `projectile-rails-root'."
  (projectile-expand-root (concat (projectile-rails-root) dir)))

(defun projectile-rails--file-exists-p (filepath)
  "Return t if relative FILEPATH exists within current project."
  (file-exists-p (projectile-rails-expand-root filepath)))

(defun projectile-rails--irb-needs-nomultiline-p ()
  "Return t if the IRB of the console needs the --nomultiline argument.
Every IRB since 1.2.0 does. That is the answer too when there is no local
IRB, because the console can run elsewhere, for example in a container."
  (condition-case nil
      (inf-ruby--irb-needs-nomultiline-p)
    (error t)))

(defun projectile-rails-console (arg)
  "Start a rails console, asking for which if ARG is not nil."
  (interactive "P")
  (projectile-rails-with-root
   (let ((rails-console-command (projectile-rails--rails-command "console" projectile-rails-custom-console-command)))

     (when (projectile-rails--irb-needs-nomultiline-p)
       (setq rails-console-command (concat rails-console-command " -- --nomultiline --noreadline")))

     (with-demoted-errors "Error: %S"
       (inf-ruby-console-run
        (if (>= (or (car arg) 0) 4)
            (read-string "rails console: " rails-console-command)
          rails-console-command)
        "rails"))
     (projectile-rails-mode +1))))

(defconst projectile-rails--db-config-script
  "source = File.read('config/database.yml')
yaml = begin
  ERB.new(source, trim_mode: '-').result
rescue StandardError, ScriptError
  # The code needs the application, for example its credentials
  source.gsub(/<%.*?%>/m, '')
end
# YAML.load rejects aliases since Ruby 3.1
JSON.dump(YAML.public_send(YAML.respond_to?(:unsafe_load) ? :unsafe_load : :load, yaml), STDOUT)"
  "Ruby script that prints config/database.yml as JSON.")

(defun projectile-rails--db-config ()
  "Return contents of config/database.yml as a list."
  (projectile-rails-with-root
   (with-temp-buffer
     (if (eql 0 (process-file "ruby" nil '(t nil) nil "-ryaml" "-rjson" "-rerb" "-e" projectile-rails--db-config-script))
         (json-read-from-string (buffer-string))
       (user-error "Could not read config/database.yml")))))

(defvar projectile-rails--sql-adapters->products
  '(("mysql2"         "mysql")
    ("trilogy"        "mysql")
    ("mysql"          "mysql")
    ("jdbcmysql"      "mysql")

    ("postgres"       "postgres")
    ("postgresql"     "postgres")
    ("postgis"        "postgres")
    ("jdbcpostgresql" "postgres")

    ("sqlite"         "sqlite")
    ("sqlite3"        "sqlite")
    ("jdbcsqlite3"    "sqlite")

    ("informix"       "informix")
    ("ingres"         "ingres")
    ("interbase"      "interbase")
    ("linter"         "linter")
    ("ms"             "ms")
    ("sqlserver"      "ms")
    ("oracle"         "oracle")
    ("oracle_enhanced" "oracle")
    ("solid"          "solid")
    ("sybase"         "sybase")
    ("vertica"        "vertica"))
  "Mapping between ruby libraries and Emacs sql adapters.")

(defun projectile-rails--choose-sql-product ()
  "Ask for the SQL product, and return it."
  (let* ((products (-uniq (-map #'cadr projectile-rails--sql-adapters->products)))
         (choice (projectile-completing-read "SQL product: " products)))
    (if (member choice products)
        (intern choice)
      (user-error "No SQL product %s" choice))))

(defun projectile-rails--sql-product (env)
  "Return the SQL product of the environment ENV.
Ask for it when there is no Ruby to read config/database.yml, for example
because the application runs in a container."
  (if (executable-find "ruby" t)
      (projectile-rails--determine-sql-product env)
    (projectile-rails--choose-sql-product)))

(defun projectile-rails--database-adapter (database)
  "Return the adapter of DATABASE, an alist, or the scheme of its url."
  (let ((url (cdr (assoc-string "url" database))))
    (or (cdr (assoc-string "adapter" database))
        (and url (cadr (s-match "\\`\\([^:]+\\):" url))))))

(defun projectile-rails--determine-sql-product (env)
  "Return Emacs sql adapter that should be used for the given project.

ENV is the name of the rails environment. When it has several
databases the first one is used, like rails dbconsole does."
  (let* ((config (cdr (assoc-string env (projectile-rails--db-config))))
         (databases (cons config (-filter #'consp (-map #'cdr-safe config))))
         (adapter (-some #'projectile-rails--database-adapter databases))
         (product (cadr (assoc-string adapter projectile-rails--sql-adapters->products))))
    (if product
        (intern product)
      (user-error "No SQL product for the adapter %s of %s" adapter env))))

(defun projectile-rails--choose-env ()
  "Return rails environment to use.

The candidates are based on the files found in config/environments/"
  (projectile-completing-read
   "Choose env: "
   (--map (substring it 0 -3)
    (projectile-rails-list-entries 'f-files "config/environments/"))))

(defun projectile-rails--start-sql-client (product command buffer-name)
  "Run COMMAND, a list of strings, as the client of PRODUCT in BUFFER-NAME.
The settings of PRODUCT that this overrides are restored after."
  (let* ((program (car command))
         (features `((:sqli-login ())
                     (:sqli-options ())
                     ;; SQL mode looks in `exec-path' only, and bin/rails is in the application
                     (:sqli-program ,(if (file-name-directory program)
                                         (file-local-name (expand-file-name program))
                                       program))
                     (:sqli-comint-func ,(lambda (_ __ &optional buf-name)
                                           (sql-comint product (cdr command) buf-name)))))
         (original-features (--map (list (car it) (sql-get-product-feature product (car it))) features)))
    (cl-flet ((set-features (features)
                (cl-loop for (feature value) in features
                         do (sql-set-product-feature product feature value))))
      (unwind-protect
          (progn
            (set-features features)
            (sql-product-interactive product buffer-name))
        (set-features original-features)))))

(defun projectile-rails-dbconsole ()
  "Run rails-dbconsole command.

The buffer for interacting with SQL client is created via
`sql-product-interactive'. Each environment of each application has its
own buffer, which is shown when its client runs already."
  (interactive)
  (require 'sql)

  (projectile-rails-with-root
   (let* ((env (projectile-rails--choose-env))
          ;; The whole path, because two applications can have the same directory name
          (buffer-name (format "*SQL: %s %s*" (abbreviate-file-name (directory-file-name (projectile-rails-root))) env))
          (product (projectile-rails--sql-product env))
          (command (projectile-rails--rails-command "dbconsole" projectile-rails-custom-dbconsole-command)))
     (if (comint-check-proc buffer-name)
         (pop-to-buffer buffer-name)
       (projectile-rails--start-sql-client product (-snoc (split-string-shell-command (s-trim command)) "-e" env) buffer-name)))))

(defun projectile-rails--auto-insert-setup-p (current-project-cond)
  "Check if Auto-insert mode is active.
Return t if passed CURRENT-PROJECT-COND has been activated
with function `define-auto-insert'."
  (seq-some
   (pcase-lambda (`(,cond . ,_))
     (equal current-project-cond cond))
   auto-insert-alist))

(defun projectile-rails--setup-auto-insert ()
  "Activate auto-insertion for all ruby files in the project.
Call `define-auto-insert' with condition for ruby files
under the current project.

If `auto-insert-alist' holds already the condition for the
current project it does nothing. So it safe to call it many times
like in a minor mode hook."
  (let* ((file-re (format "^%s.*\\.rb$" (regexp-quote (projectile-rails-root))))
         (current-project-cond `(,file-re . "projectile-rails")))
    (unless (projectile-rails--auto-insert-setup-p current-project-cond)
      (define-auto-insert
        current-project-cond
        ;; The options can have changed since this was set up
        [(lambda ()
           (when (and projectile-rails-expand-snippet (bound-and-true-p yas-minor-mode))
             (let ((snippet (projectile-rails-corresponding-snippet)))
               (when snippet
                 (insert snippet)
                 (projectile-rails-expand-yas-buffer)))))]))))

(defun projectile-rails-setup-auto-insert-maybe ()
  "Setup Auto-insert mode for the current project.
In order to expand snippet in newly created buffers variable
`projectile-rails-expand-snippet' needs to be non-nil,
and `auto-insert-mode' and `yas-minor-mode' enabled."
  (when (and projectile-rails-expand-snippet
             (fboundp 'yas-expand-snippet)
             (projectile-rails-root))
    (projectile-rails--setup-auto-insert)))

(defun projectile-rails-expand-yas-buffer ()
  "Called right after buffer is populate with snippet by Auto-insert mode."
  (yas-expand-snippet (buffer-string) (point-min) (point-max) '((yas-indent-line 'nothing))))

(defun projectile-rails--snippet-indentation (depth)
  "Return the indentation of a line of ruby nested DEPTH levels deep."
  (let ((column (* depth ruby-indent-level)))
    (if indent-tabs-mode
        (concat (make-string (/ column tab-width) ?\t) (make-string (% column tab-width) ?\s))
      (make-string column ?\s))))

(defun projectile-rails-nested-snippet (definition name)
  "Return a snippet with DEFINITION nested in the modules of NAME.
DEFINITION is the line that opens the constant, in which \"%s\" is
replaced with its name, for example \"class %s < ApplicationJob\".
NAME is a path such as \"foo/bar\"."
  (let* ((parts (projectile-rails-classify name))
         (definitions (s-join
                       ""
                       (--map-indexed
                        (let ((suffix (projectile-rails--snippet-indentation (1+ it-index))))
                          (s-lex-format "module ${it}\n${suffix}"))
                        (butlast parts))))
         (definition-clojure (s-join
                              "\n"
                              (nreverse
                               (--map-indexed
                                (let ((prefix (projectile-rails--snippet-indentation it-index)))
                                  (s-lex-format "${prefix}end"))
                                parts))))
         (snippet-end (concat (projectile-rails--snippet-indentation (length parts)) "$2\n"))
         (format-string (concat
                         definitions
                         definition
                         "\n"
                         snippet-end
                         definition-clojure)))
    (format format-string (-last-item parts))))

(defun projectile-rails--snippet-for-model (name)
  "Return snippet as string for a file containing a Rails model with NAME."
  (format
   (if (projectile-rails--file-exists-p "app/models/application_record.rb")
       "class %s < ${1:ApplicationRecord}\n$2\nend"
     "class %s < ${1:ActiveRecord::Base}\n$2\nend")
   (s-join "::" (projectile-rails-classify name))))

(defun projectile-rails--snippet-for-lib (name)
  "Return snippet as string for a file under lib/ with NAME."
  (projectile-rails-nested-snippet "${1:module} %s" name))

(defun projectile-rails--snippet-for-class (name)
  "Return snippet as string for a file containing a class with NAME."
  (projectile-rails-nested-snippet "${1:class} %s" name))

(defun projectile-rails-corresponding-snippet ()
  "Return the snippet of `projectile-rails-snippets' for the current file."
  (let* ((path (concat "/" (file-relative-name (buffer-file-name) (projectile-rails-root))))
         (snippet (cl-loop for (regexp . snippet) in projectile-rails-snippets
                           when (string-match regexp path)
                           return (let ((name (match-string 1 path)))
                                    (if (stringp snippet)
                                        (s-replace "%s" (s-join "::" (projectile-rails-classify name)) snippet)
                                      (funcall snippet name))))))
    (if (and snippet projectile-rails-expand-snippet-with-magic-comment)
        (format "# frozen_string_literal: true\n\n%s" snippet)
      snippet)))

(defun projectile-rails--goto-file-at-point (f)
  "Let name and line variables and call F."
  (let ((name (projectile-rails-name-at-point))
        (line (projectile-rails-current-line))
        (case-fold-search nil))
    (funcall f name line)))

(defun projectile-rails--views-goto-file-at-point (name line)
  "Jump to Rails view NAME, at line LINE.
A constant is not a view: a line can render a serializer or a component."
  (cond
   ((and (string-match-p "\\_<render\\_>" line)
         (not (string-match-p "^\\(::\\)?[A-Z]" name)))
    (projectile-rails-goto-template-at-point) t)

   ((string-match-p "\\_<javascript_include_tag\\_>" line)
    (projectile-rails-goto-asset-at-point projectile-rails-javascript-dirs) t)

   ((string-match-p "\\_<stylesheet_link_tag\\_>" line)
    (projectile-rails-goto-asset-at-point projectile-rails-stylesheet-dirs) t)))

(defun projectile-rails--stylesheet-goto-file-at-point (_name line)
  "Jump to Rails stylesheet NAME, at line LINE."
  (when (string-match-p "^\\s-*\\(?:\\*= require\\|@import\\) .+\\s-*$" line)
    (projectile-rails-goto-asset-at-point projectile-rails-stylesheet-dirs)
    t))

(defun projectile-rails--javascript-goto-file-at-point (_name line)
  "Jump to Rails javascript file NAME, at line LINE."
  (when (string-match-p "^\\s-*\\(?://\\|#\\)= require .+\\s-*$" line)
    (projectile-rails-goto-asset-at-point projectile-rails-javascript-dirs)
    t))

(defun projectile-rails--ruby-goto-file-at-point (name line)
  "Jump to ruby file NAME, at line LINE."
  (cond
   ((string-match-p "\\_<require_relative\\_>" line)
    (projectile-rails--visit (expand-file-name (projectile-rails--ensure-suffix (projectile-rails-filename-at-point) ".rb"))) t)

   ((and (string-match-p "\\(?:^\\|[^.]\\)\\_<require\\_>[ \t(]*['\"]" line)
         (projectile-rails--goto-lib (projectile-rails-filename-at-point))) t)

   ((string-match-p "\\(?:^\\|[^.]\\)\\_<\\(?:require\\|gem\\)\\_>:?[ \t(]*['\"]" line)
    (projectile-rails-goto-gem (projectile-rails-filename-at-point)) t)

   ((string-match-p "^[a-z]" name)
    ;; NAME can be singular already: the inflections give canva for canvas
    (projectile-rails-find-constant (inflection-singularize-string name) name) t)

   ((string-match-p "^\\(::\\)?[A-Z]" name)
    (projectile-rails-goto-constant-at-point) t)))

;;;###autoload
(defun projectile-rails-views-goto-file-at-point ()
  "Try to find a view file at point.
Will try to look for a template or partial file, and assets file."
  (interactive)
  (projectile-rails--goto-file-at-point
   'projectile-rails--views-goto-file-at-point))

;;;###autoload
(defun projectile-rails-stylesheet-goto-file-at-point ()
  "Try to find stylesheet file at point."
  (interactive)
  (projectile-rails--goto-file-at-point
   'projectile-rails--stylesheet-goto-file-at-point))

;;;###autoload
(defun projectile-rails-javascript-goto-file-at-point ()
  "Try to find javascript file at point."
  (interactive)
  (projectile-rails--goto-file-at-point
   'projectile-rails--javascript-goto-file-at-point))

;;;###autoload
(defun projectile-rails-ruby-goto-file-at-point ()
  "Try to find ruby file at point."
  (interactive)
  (projectile-rails--goto-file-at-point
   'projectile-rails--ruby-goto-file-at-point))

;;;###autoload
(defun projectile-rails-goto-file-at-point ()
  "Try to find file at point."
  (interactive)
  (projectile-rails--goto-file-at-point
   (lambda (name line)
     (cl-loop for f in '(projectile-rails--stylesheet-goto-file-at-point
                      projectile-rails--javascript-goto-file-at-point
                      projectile-rails--views-goto-file-at-point
                      projectile-rails--ruby-goto-file-at-point)
           thereis (funcall f name line)))))

(defun projectile-rails-classify (name)
  "Split NAME by '/' character and classify each of the element.
The words that are acronyms of the application are written like them."
  (let ((acronyms (--map (cons (downcase it) it) (projectile-rails--acronyms))))
    (--map (mapconcat (lambda (word) (or (cdr (assoc word acronyms)) (upcase-initials word))) (split-string it "_") "")
           (split-string name "/"))))

(defun projectile-rails--acronyms ()
  "Return the acronyms that the application declares, such as \"OAuth\"."
  (let ((file (concat (projectile-rails-root) "config/initializers/inflections.rb")))
    (when (file-readable-p file)
      (with-temp-buffer
        (insert-file-contents file)
        (cl-loop while (re-search-forward "^[^#\n]*\\.acronym[ \t(]+['\"]\\([^'\"\n]+\\)['\"]" nil t)
                 collect (match-string 1))))))

(defun projectile-rails--downcase-acronyms (name)
  "Return NAME with the acronyms of the application as separate words.
For example \"MyOAuthClient\" gives \"My_oauthClient\"."
  (let ((acronyms (projectile-rails--acronyms))
        (case-fold-search nil))
    (if (null acronyms)
        name
      (with-temp-buffer
        (insert name)
        (goto-char (point-min))
        (while (re-search-forward (regexp-opt acronyms) nil t)
          (unless (looking-at-p "[a-z]")
            (let ((separator (if (string-match-p "[A-Za-z0-9]" (string (or (char-before (match-beginning 0)) ?/))) "_" "")))
              (replace-match (concat separator (downcase (match-string 0))) t t))))
        (buffer-string)))))

(defun projectile-rails-declassify (name)
  "Convert NAME to a relative filepath."
  (let ((case-fold-search nil))
    (downcase
     (replace-regexp-in-string
      "::" "/"
      (replace-regexp-in-string
       "\\([a-z0-9]\\)\\([A-Z]\\)" "\\1_\\2"
       (replace-regexp-in-string
        "\\([A-Z]\\)\\([A-Z][a-z]\\)" "\\1_\\2" (projectile-rails--downcase-acronyms name)))))))

(defun projectile-rails--server-buffer ()
  "Return the server buffer of the current application, if there is one."
  (let ((root (projectile-rails-root)))
    (--first (with-current-buffer it
               (and (derived-mode-p 'projectile-rails-server-mode)
                    ;; A command that starts with cd changes `default-directory'
                    (let ((default-directory compilation-directory))
                      (equal root (projectile-rails-root)))))
             (buffer-list))))

(defun projectile-rails-server ()
  "Run rails server command, or show its buffer when it runs already.
Each application has its own buffer."
  (interactive)
  (when (not (projectile-rails--file-exists-p "config/environment.rb"))
    (user-error "You're not running it from a rails application"))
  (let* ((buffer (projectile-rails--server-buffer))
         (name (if buffer (buffer-name buffer) (generate-new-buffer-name projectile-rails-server-buffer-name)))
         (compilation-buffer-name-function (lambda (_mode) name)))
    (if (and buffer (get-buffer-process buffer))
        (switch-to-buffer buffer)
      (projectile-rails-with-root
       (compile (projectile-rails--rails-command "server" projectile-rails-custom-server-command)
                'projectile-rails-server-mode)))))

(defun projectile-rails--completion-in-region ()
  "Apply Rails generators for text completion in region."
  (interactive)
  (let ((generators (--map (concat (car it) " ") projectile-rails-generators)))
    (when (<= (minibuffer-prompt-end) (point))
      (completion-in-region (minibuffer-prompt-end) (point-max)
                            generators))))

(defun projectile-rails--generate-with-completion (command)
  "Execute Rails generator COMMAND with input completion."
  (let ((keymap (copy-keymap minibuffer-local-map)))
    (define-key keymap (kbd "TAB") 'projectile-rails--completion-in-region)
    (concat command (read-from-minibuffer command nil keymap))))

(defun projectile-rails-generate ()
  "Run rails generate command."
  (interactive)
  (projectile-rails-with-root
   (let ((command-prefix (projectile-rails--rails-command "generate " projectile-rails-custom-generate-command)))
     (compile
      (projectile-rails--generate-with-completion command-prefix)
      'projectile-rails-generate-mode))))

(defun projectile-rails--destroy-read (command)
  "Collect user input for COMMAND."
  (let ((keymap (copy-keymap minibuffer-local-map)))
    (define-key keymap (kbd "TAB") 'exit-minibuffer)
    (read-from-minibuffer command nil keymap)))

(defun projectile-rails--generated-names (dirs)
  "Return the names of what was generated in DIRS, a list of (DIR RE)."
  (-uniq (cl-loop for (dir re) in dirs
                  append (--keep (cadr (s-match re it)) (projectile-rails-dir-files (projectile-rails-expand-root dir))))))

(defun projectile-rails--complete-generator (command user-input)
  "Return the generator that USER-INPUT, typed after COMMAND, starts.
Ask which one when there are several, and return nil without any."
  (let ((generators (all-completions user-input projectile-rails-generators)))
    (cond ((member user-input generators) user-input)
          ((cdr generators)
           (let ((choice (projectile-completing-read command generators)))
             (if (assoc choice projectile-rails-generators)
                 choice
               (user-error "No generator %s" choice))))
          (t (car generators)))))

(defun projectile-rails--destroy-with-completion (command)
  "Execute Rails destroy COMMAND with input completion."
  (let* ((user-input (projectile-rails--destroy-read command))
         (generator (projectile-rails--complete-generator command user-input)))
    (if generator
        (let ((prompt (concat command generator " "))
              (dirs (cadr (assoc generator projectile-rails-generators))))
          (concat prompt (projectile-completing-read prompt (projectile-rails--generated-names dirs))))
      (concat command user-input))))

(defun projectile-rails-destroy ()
  "Run rails destroy command."
  (interactive)
  (projectile-rails-with-root
   (let ((command-prefix (projectile-rails--rails-command "destroy " projectile-rails-custom-destroy-command)))
     (compile
      (projectile-rails--destroy-with-completion command-prefix)
      'projectile-rails-compilation-mode))))

(defun projectile-rails-sanitize-and-goto-file (dir name &optional ext)
  "Sanitize DIR, NAME and EXT then passe them to `projectile-rails-goto-file'."
  (projectile-rails-goto-file
   (concat
    (projectile-rails-sanitize-dir-name dir) (projectile-rails-declassify name) ext)))

(defun projectile-rails-goto-file (filepath &optional ask)
  "Find FILEPATH after expanding root.
When it does not exist, ask whether to create it if ASK is not nil, and
otherwise signal a `user-error'."
  (let ((path (projectile-rails-expand-root filepath)))
    (if ask
        (projectile-rails-ff path t)
      (projectile-rails--visit path))))

(defun projectile-rails--visit (path)
  "Visit the file PATH, or signal a `user-error' when it does not exist."
  (or (projectile-rails-ff path)
      (user-error "File %s does not exist" path)))

(defun projectile-rails--gem-path (gem)
  "Return the directory of GEM as reported by `bundle info'.
Signal a `user-error' with the command output when it is not found."
  (projectile-rails-with-root
   (with-temp-buffer
     (let* ((status (process-file "bundle" nil t nil "info" gem))
            (output (buffer-string))
            (case-fold-search nil)
            ;; When no gem has that name, Bundler describes the only one whose
            ;; name contains it.
            (dir (and (eql status 0)
                      (string-match-p (format "^  \\* %s (" (regexp-quote gem)) output)
                      (string-match "^\tPath: \\(.+\\)$" output)
                      (concat (file-remote-p default-directory) (match-string 1 output)))))
       (if (and dir (file-directory-p dir))
           dir
         (user-error "Could not find gem %s with `bundle info': %s" gem (s-trim output)))))))

(defun projectile-rails-goto-gem (gem)
  "Open the directory of the gem providing GEM, a require path or gem name.
The files of a gem can have an underscore that its name lacks: the ones of
activesupport are in active_support."
  (let* ((name (car (s-split "/" gem)))
         (other-name (s-replace "_" "" name)))
    (dired (condition-case err
               (projectile-rails--gem-path name)
             (user-error
              (or (and (not (equal other-name name))
                       (ignore-error user-error (projectile-rails--gem-path other-name)))
                  (signal (car err) (cdr err))))))))

(defun projectile-rails--goto-lib (path)
  "Visit the file of lib/ that `require' loads for PATH.
Return nil when there is none."
  (projectile-rails-ff (projectile-rails-expand-root (concat "lib/" (projectile-rails--ensure-suffix path ".rb")))))

(defun projectile-rails--asset-res (directory path)
  "Return regexps for the asset that PATH names in DIRECTORY, a regexp.
PATH can leave out the extension, and the underscore of a partial. The
first regexp only accepts the extensions of the scripts and stylesheets,
because the end of another name looks like an extension: jquery.cookie.js
is not jquery."
  (let ((name (format "\\`%s%s_?%s"
                      directory
                      (regexp-quote (or (file-name-directory path) ""))
                      (regexp-quote (file-name-nondirectory path)))))
    (list (format "%s\\(?:\\'\\|%s\\|%s\\)" name projectile-rails-javascript-re projectile-rails-stylesheet-re)
          (format "%s\\.[^/]+\\'" name))))

(defun projectile-rails-goto-asset-at-point (dirs)
  "Try to find and go to an asset under the point.

DIRS are directories where to look for assets. An asset at the path under
the point comes before one that is deeper in DIRS. A path that starts with
\"./\" or \"../\" is first looked up from the current directory."
  (let* ((name (projectile-rails-filename-at-point))
         (relative (string-match-p "\\`['\"]?\\.\\.?/" (thing-at-point 'filename)))
         (path (file-relative-name (expand-file-name name) (projectile-rails-root)))
         (assets (cl-loop for dir in dirs
                          append (--map (concat dir it) (projectile-rails-dir-files (projectile-rails-expand-root dir)))))
         (dirs-re (regexp-opt dirs))
         (asset (cl-loop for re in (append (and relative (projectile-rails--asset-res "" path))
                                           (projectile-rails--asset-res dirs-re name)
                                           (projectile-rails--asset-res (concat dirs-re ".*/") name))
                         thereis (--first (string-match-p re it) assets))))
    (unless asset
      (user-error "Could not find the asset %s" name))
    (projectile-rails-goto-file asset)))

(defun projectile-rails-goto-constant-at-point ()
  "Try to find and go to a Ruby constant at point."
  (let ((bounds (projectile-rails--complete-bounds)))
    ;; In a template, the method called on the constant can be in BOUNDS too
    (projectile-rails-find-constant (car (s-split "\\." (buffer-substring (car bounds) (cdr bounds)))))))

;; Stolen from robe
(defun projectile-rails--complete-bounds ()
  (cons
   (save-excursion
     (while (or (not (zerop (skip-syntax-backward "w_")))
                (not (zerop (skip-chars-backward ":")))))
     (point))
   (save-excursion
     (while (or (not (zerop (skip-syntax-forward "w_")))
                (not (zerop (skip-chars-forward ":")))))
     (point))))

(defun projectile-rails--parent-directories (file)
  "Return the directories from the root of the application to the one of FILE."
  (let ((root (f-slash (f-canonical (projectile-rails-root))))
        directories)
    (f-traverse-upwards (lambda (directory)
                          (push (f-canonical directory) directories)
                          (equal root (f-slash (f-canonical directory))))
                        (f-dirname file))
    directories))

(defun projectile-rails-find-constant (&rest names)
  "Visit the file of the first constant of NAMES that has one."
  (let ((choices (-some #'projectile-rails--constant-files names)))
    (unless choices
      (user-error "Could not find anything"))
    (find-file (if (cdr choices)
                   (projectile-completing-read "Which exactly?: " choices)
                 (car choices)))))

(defun projectile-rails--constant-files (name)
  "Return the files that can define the constant NAME, from the current file."
  (let* ((file-name (format "%s.rb" (projectile-rails-declassify name)))
         (code-dirs (-filter #'f-exists? (-map #'projectile-rails-expand-root (projectile-rails--code-directories))))
         ;; The file name of a top-level constant (e.g. ::Classname) starts with a "/"
         (lookup-dirs (if (f-absolute? file-name)
                          code-dirs
                        (-concat
                         ;; 1. Look in current file namespace
                         (list (f-no-ext buffer-file-name))
                         ;; 2. Look in local namespace hierarchy
                         (projectile-rails--parent-directories buffer-file-name)
                         ;; 3. Look in code directories
                         code-dirs)))
         (lookup-paths (--map (f-join it (s-chop-prefix "/" file-name)) lookup-dirs)))
    ;; The same file can have two paths when the application is behind a symbolic link
    (cl-remove-duplicates (-filter #'f-exists? lookup-paths) :test #'file-equal-p :from-end t)))

(defun projectile-rails--code-directories ()
  (let ((app-dirs (projectile-rails-list-entries 'f-directories "app/")))
    (-concat
     (--map (concat "app/" it "/") app-dirs)
     (--map (concat "app/" it "/concerns/") app-dirs)
     '("lib/"))))

(defun projectile-rails--view-p (path)
  (string-prefix-p "app/views/" (s-chop-prefix (projectile-rails-root) path)))

(defun projectile-rails--ignore-buffer-p ()
  "Return t if `projectile-rails' should not be enabled for the current buffer."
  (string-match-p "\\*\\(Minibuf-[0-9]+\\|helm mini\\|helm projectile\\)\\*" (buffer-name)))

(defun projectile-rails-extract-region (partial-name)
  "Extract region to a partial called PARTIAL-NAME.

If called interactively will ask user for the PARTIAL-NAME."
  (interactive (list (read-file-name "The name of the partial: " default-directory)))
  (let ((projectile-rails-expand-snippet nil)
        (view (projectile-rails--view-p (buffer-file-name)))
        (snippet (cdr (assoc (f-ext partial-name) projectile-rails-extracted-region-snippet)))
        (path (replace-regexp-in-string "\/_" "/" (s-chop-prefix
                                                   (file-truename (projectile-rails-expand-root "app/views/"))
                                                   (replace-regexp-in-string "\\.[^/]*\\'" "" (file-truename partial-name))))))
    (when (and view (not snippet))
      (user-error "No way to render the partial %s is known" (file-name-nondirectory partial-name)))
    (kill-region (region-beginning) (region-end))
    (deactivate-mark)
    (when view
      (insert (format snippet path))
      (indent-according-to-mode)
      (when (not (looking-at-p "\n"))
        (insert "\n")))
    (find-file partial-name)
    (yank)
    (indent-region (point-min) (point-max))))

(defun projectile-rails-template-name (template)
  (-first-item (s-split "\\." (-last-item (s-split "/" template)))))

(defun projectile-rails-template-format (template)
  (let ((at-point-re "\\.\\([^./]+\\)\\.[^./]+$")
        (at-line-re "formats\\(?:'\"\\|:\\)?\\s-*\\(?:=>\\)?\\s-*\\[[:'\"]\\([a-zA-Z0-9]+\\)['\"]?\\]")
        (respond-to-re "\\_<format\\.\\([a-z_]+\\)"))
    (cadr (or (s-match at-point-re template)
              (s-match at-line-re (projectile-rails-current-line))
              (s-match respond-to-re (projectile-rails-current-line))
              (s-match at-point-re (buffer-file-name))))))

(defun projectile-rails-template-dir (template)
  (projectile-rails-sanitize-dir-name
   (cond ((string-match "\\(.+\\)/[^/]+$" template)
          (projectile-rails-expand-root
           (concat "app/views/" (match-string 1 template))))
         ((string-match "app/controllers/\\(.+\\)_controller\\.rb$" (buffer-file-name))
          (projectile-rails-expand-root
           (concat "app/views/" (match-string 1 (buffer-file-name)))))
         (t
          default-directory))))

(defun projectile-rails--goto-template-at-point (dir name format)
  (cl-loop for processor in '("erb" "haml" "slim" "jbuilder" "builder" "rabl")
        for template = (s-lex-format "${dir}${name}.${format}.${processor}")
        for partial = (s-lex-format "${dir}_${name}.${format}.${processor}")
        thereis (or
                 (projectile-rails-ff template)
                 (projectile-rails-ff partial))))

(defun projectile-rails--html-fallback-p (format)
  "Return t if the current file renders the HTML templates too, as Rails does.
FORMAT is the format of the template that it renders."
  (and (member format '("js" "turbo_stream"))
       (string-match-p (concat "\\." format "\\.[^./]+\\'") (buffer-file-name))
       t))

(defun projectile-rails-goto-template-at-point ()
  "Visit a template or a partial under the point.
The format is assumed to be html when nothing around the point tells it.
A JavaScript or Turbo Stream template can render an HTML one too.
If there is no such template open the directory it should be in, when
that exists."
  (interactive)
  (let* ((template (projectile-rails-filename-at-point))
         (dir (projectile-rails-template-dir template))
         (name (projectile-rails-template-name template))
         (format (or (projectile-rails-template-format template) "html"))
         (formats (if (projectile-rails--html-fallback-p format) (list format "html") (list format))))
    (or (cl-loop for template-dir in (list dir (projectile-rails-expand-root "app/views/application/"))
                 thereis (--some (projectile-rails--goto-template-at-point template-dir name it) formats))
        (if (file-directory-p dir)
            (progn
              (message "Could not find the %s template %s" format name)
              (dired dir))
          (user-error "Could not find the %s template %s" format name)))))

(defun projectile-rails-goto-gemfile ()
  "Visit Gemfile."
  (interactive)
  (projectile-rails-goto-file "Gemfile"))

(defun projectile-rails-goto-package ()
  "Visit package.json file."
  (interactive)
  (projectile-rails-goto-file "package.json"))

(defun projectile-rails-goto-schema ()
  "Visit db/schema.rb file."
  (interactive)
  (projectile-rails-goto-file "db/schema.rb"))

(defun projectile-rails-goto-seeds ()
  "Visit db/seed.rb file."
  (interactive)
  (projectile-rails-goto-file "db/seeds.rb"))

(defun projectile-rails-goto-routes ()
  "Visit config/routes.rb file."
  (interactive)
  (projectile-rails-goto-file "config/routes.rb"))

(defun projectile-rails-goto-spec-helper ()
  "Visit spec/spec_helper.rb file."
  (interactive)
  (projectile-rails-goto-file "spec/spec_helper.rb"))

(defun projectile-rails-ff (path &optional ask)
  "Call `find-file' function on PATH when it is not nil and the file exists.

If file does not exist and ASK in not nil it will ask user to proceed."
  (if (or (and path (file-exists-p path))
          (and ask (yes-or-no-p (s-lex-format "File does not exists. Create a new buffer ${path} ?"))))
      (find-file path)))

(defun projectile-rails-name-at-point ()
  (projectile-rails-sanitize-name (symbol-name (symbol-at-point))))

(defun projectile-rails-filename-at-point ()
  (projectile-rails-sanitize-name (or (thing-at-point 'filename) (user-error "No file at point"))))

(defun projectile-rails-apply-ansi-color ()
  (ansi-color-apply-on-region compilation-filter-start (point)))

(defun projectile-rails--watch-for-password-prompt ()
  "Read a password in the minibuffer when the new output asks for one.
Comint does not see the output of a compilation."
  (comint-watch-for-password-prompt (buffer-substring-no-properties compilation-filter-start (point))))

(defun projectile-rails-find-file-line (button)
  "Find file and goto line as described by BUTTON.
The file is relative to the directory of the gem when BUTTON has one."
  (let* ((gem (button-get button 'gem))
         (name (button-get button 'file))
         (file (if (file-name-absolute-p name)
                   (projectile-rails--on-host name)
                 (expand-file-name name (and gem (projectile-rails--gem-path gem))))))
    (unless (file-exists-p file)
      (user-error "File %s does not exist" file))
    (find-file file))
  ;; Emacs 30 and older warn about calling `goto-line' from Lisp
  (with-no-warnings
    (goto-line (string-to-number (button-get button 'line)))))

(define-button-type 'projectile-rails-button
  'help-echo "mouse-2, RET: Goto line in file"
  'follow-link t
  'action #'projectile-rails-find-file-line)

(defun projectile-rails--on-host (path)
  "Return the absolute PATH as one of the host where the application is."
  (concat (file-remote-p default-directory) path))

(defun projectile-rails--log-buffer-find-template (button)
  "Visit the template of BUTTON.
Rails logs it relative to app/views, or to the root of the application
when it is in another directory of views, or whole when it is in a gem."
  (let ((template (button-label button)))
    (cond ((file-name-absolute-p template)
           (projectile-rails--visit (projectile-rails--on-host template)))
          ((string-match-p "/app/views/" template)
           (projectile-rails-goto-file template))
          (t
           (projectile-rails-goto-file (concat "app/views/" template))))))

(defun projectile-rails--log-buffer-find-controller (button)
  (projectile-rails-sanitize-and-goto-file "app/controllers/" (button-label button) ".rb"))

(defun projectile-rails--generate-buffer-make-buttons (buffer _message)
  (with-current-buffer buffer
    (goto-char 0)
    (while (re-search-forward projectile-rails-generate-filepath-re (max-char) t)
      (make-button
       (match-beginning 1)
       (match-end 1)
       'action
       'projectile-rails-generate-ff
       'follow-link
       t))))

(defun projectile-rails--compilation-buffer-stop-input (buffer _message)
  "Make BUFFER behave like a `compilation-mode' buffer."
  (with-current-buffer buffer
    (use-local-map compilation-mode-map)
    (setq buffer-read-only t)))

(defconst projectile-rails--file-line-re
  (let ((separators " \t\"'`(<["))
    (concat "\\(?:^\\|[" separators "]\\|\033\\[[0-9;]*m\\)"
            "\\(?:\\([-_.a-z0-9]+\\) ([^ )]+) \\)?"
            "\\(\\(?:[a-z]:\\)?[^:\n\033" separators "]+\\.[a-z]+\\):\\([0-9]+\\):"))
  "Regexp matching a file and its line number in a backtrace.
The first group is the gem, for a line like \"rack (3.1.8) lib/rack.rb:1:\".
It matches from the start of a word only: starting at each character
is slow on a long word.")

(defun projectile-rails-server-make-buttons ()
  "Make the links of the new output.
The output can start in the middle of a path, so the line where it starts
is searched again, unless it is long: that would be slow for a line that
arrives in many pieces."
  (let* ((line-start (save-excursion (goto-char compilation-filter-start) (line-beginning-position)))
         (start (if (< (- compilation-filter-start line-start) 1000) line-start compilation-filter-start)))
    (--each (overlays-in start compilation-filter-start)
      (when (overlay-get it 'button)
        (delete-overlay it)))
    (projectile-rails--log-buffer-make-buttons start (point))))

(defun projectile-rails--log-buffer-make-buttons (start end)
  (save-excursion
    (goto-char start)
    (while (< (point) end)
      (cond ((re-search-forward "Rendered \\(?:layout \\|collection of \\)?\\([^ ]+/[^ ]+\\)" (line-end-position) t)
             (make-button (match-beginning 1) (match-end 1) 'action 'projectile-rails--log-buffer-find-template 'follow-link t))
            ((re-search-forward "Processing by \\(.+\\)#\\(?:[^ ]+\\)" (line-end-position) t)
             (make-button (match-beginning 1) (match-end 1) 'action 'projectile-rails--log-buffer-find-controller 'follow-link t))
            ((re-search-forward projectile-rails--file-line-re (line-end-position) t)
             (make-button (match-beginning 2) (match-end 3)
                          'type 'projectile-rails-button
                          'gem (match-string 1)
                          'file (match-string 2)
                          'line (match-string 3))))
      (forward-line))))

(defun projectile-rails-server-terminate ()
  (let ((process (get-buffer-process (current-buffer))))
    (when process (signal-process process 15))))

(defun projectile-rails-generate-ff (button)
  (find-file (projectile-rails-expand-root (button-label button))))

(defun projectile-rails-sanitize-name (name)
  (when (or
         (and (s-starts-with? "'" name) (s-ends-with? "'" name))
         (and (s-starts-with? "\"" name) (s-ends-with? "\"" name)))
    (setq name (substring name 1 -1)))
  (when (s-starts-with? "./" name)
    (setq name (substring name 2)))
  (when (or (string-match-p "^:[^:]" name) (s-starts-with? "/" name))
    (setq name (substring name 1)))
  (when (s-ends-with? "," name)
    (setq name (substring name 0 -1)))
  name)

(defun projectile-rails-sanitize-dir-name (name)
  (projectile-rails--ensure-suffix name "/"))

(defun projectile-rails--ensure-suffix (name suffix)
  (if (s-ends-with? suffix name) name (concat name suffix)))

(defun projectile-rails-current-line ()
  (buffer-substring-no-properties (line-beginning-position) (line-end-position)))

(defvar projectile-rails-mode-goto-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "f") 'projectile-rails-goto-file-at-point)
    (define-key map (kbd "g") 'projectile-rails-goto-gemfile)
    (define-key map (kbd "r") 'projectile-rails-goto-routes)
    (define-key map (kbd "d") 'projectile-rails-goto-schema)
    (define-key map (kbd "s") 'projectile-rails-goto-seeds)
    (define-key map (kbd "h") 'projectile-rails-goto-spec-helper)
    (define-key map (kbd "p") 'projectile-rails-goto-package)
    map)
  "A goto map for `projectile-rails-mode'.")
(fset 'projectile-rails-mode-goto-map projectile-rails-mode-goto-map)

(defvar projectile-rails-mode-run-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "c") 'projectile-rails-console)
    (define-key map (kbd "s") 'projectile-rails-server)
    (define-key map (kbd "r") 'projectile-rails-rake)
    (define-key map (kbd "g") 'projectile-rails-generate)
    (define-key map (kbd "d") 'projectile-rails-destroy)
    (define-key map (kbd "b") 'projectile-rails-dbconsole)
    map)
  "A run map for `projectile-rails-mode'.")
(fset 'projectile-rails-mode-run-map projectile-rails-mode-run-map)

(defvar projectile-rails-command-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "m") 'projectile-rails-find-model)
    (define-key map (kbd "M") 'projectile-rails-find-current-model)

    (define-key map (kbd "c") 'projectile-rails-find-controller)
    (define-key map (kbd "C") 'projectile-rails-find-current-controller)

    (define-key map (kbd "v") 'projectile-rails-find-view)
    (define-key map (kbd "V") 'projectile-rails-find-current-view)

    (define-key map (kbd "j") 'projectile-rails-find-javascript)
    (define-key map (kbd "J") 'projectile-rails-find-current-javascript)

    (define-key map (kbd "s") 'projectile-rails-find-stylesheet)
    (define-key map (kbd "S") 'projectile-rails-find-current-stylesheet)

    (define-key map (kbd "h") 'projectile-rails-find-helper)
    (define-key map (kbd "H") 'projectile-rails-find-current-helper)

    (define-key map (kbd "p") 'projectile-rails-find-spec)
    (define-key map (kbd "P") 'projectile-rails-find-current-spec)

    (define-key map (kbd "t") 'projectile-rails-find-test)
    (define-key map (kbd "T") 'projectile-rails-find-current-test)

    (define-key map (kbd "n") 'projectile-rails-find-migration)
    (define-key map (kbd "N") 'projectile-rails-find-current-migration)

    (define-key map (kbd "r") 'projectile-rails-console)
    (define-key map (kbd "R") 'projectile-rails-server)

    (define-key map (kbd "u") 'projectile-rails-find-fixture)
    (define-key map (kbd "U") 'projectile-rails-find-current-fixture)

    (define-key map (kbd "w") 'projectile-rails-find-component)

    (define-key map (kbd "l") 'projectile-rails-find-lib)
    (define-key map (kbd "f") 'projectile-rails-find-feature)
    (define-key map (kbd "i") 'projectile-rails-find-initializer)
    (define-key map (kbd "o") 'projectile-rails-find-log)
    (define-key map (kbd "e") 'projectile-rails-find-environment)
    (define-key map (kbd "W") 'projectile-rails-find-webpack)
    (define-key map (kbd "a") 'projectile-rails-find-locale)
    (define-key map (kbd "@") 'projectile-rails-find-mailer)
    (define-key map (kbd "d") 'projectile-rails-find-validator)
    (define-key map (kbd "y") 'projectile-rails-find-layout)
    (define-key map (kbd "k") 'projectile-rails-find-rake-task)
    (define-key map (kbd "b") 'projectile-rails-find-job)

    (define-key map (kbd "z") 'projectile-rails-find-serializer)
    (define-key map (kbd "Z") 'projectile-rails-find-current-serializer)

    (define-key map (kbd "x") 'projectile-rails-extract-region)
    (define-key map (kbd "RET") 'projectile-rails-goto-file-at-point)

    (define-key map (kbd "g") 'projectile-rails-mode-goto-map)
    (define-key map (kbd "!") 'projectile-rails-mode-run-map)
    map)
  "Keymap after `projectile-rails-keymap-prefix'.")
(fset 'projectile-rails-command-map projectile-rails-command-map)

(defvar projectile-rails-mode-map
  (let ((map (make-sparse-keymap)))
    (when projectile-rails-keymap-prefix
      (define-key map projectile-rails-keymap-prefix 'projectile-rails-command-map))
    map)
  "Keymap for `projectile-rails-mode'.")

(easy-menu-define projectile-rails-menu projectile-rails-mode-map
  "Menu for `projectile-rails-mode'."
  '("Rails"
    ["Find model"               projectile-rails-find-model]
    ["Find controller"          projectile-rails-find-controller]
    ["Find view"                projectile-rails-find-view]
    ["Find javascript"          projectile-rails-find-javascript]
    ["Find component"           projectile-rails-find-component]
    ["Find stylesheet"          projectile-rails-find-stylesheet]
    ["Find helper"              projectile-rails-find-helper]
    ["Find spec"                projectile-rails-find-spec]
    ["Find test"                projectile-rails-find-test]
    ["Find feature"             projectile-rails-find-feature]
    ["Find migration"           projectile-rails-find-migration]
    ["Find fixture"             projectile-rails-find-fixture]
    ["Find lib"                 projectile-rails-find-lib]
    ["Find initializer"         projectile-rails-find-initializer]
    ["Find environment"         projectile-rails-find-environment]
    ["Find webpack config"      projectile-rails-find-webpack]
    ["Find log"                 projectile-rails-find-log]
    ["Find locale"              projectile-rails-find-locale]
    ["Find mailer"              projectile-rails-find-mailer]
    ["Find validator"           projectile-rails-find-validator]
    ["Find layout"              projectile-rails-find-layout]
    ["Find rake task"           projectile-rails-find-rake-task]
    ["Find job"                 projectile-rails-find-job]
    ["Find serializer"          projectile-rails-find-serializer]
    "--"
    ["Go to file at point"      projectile-rails-goto-file-at-point]
    "--"
    ["Go to Gemfile"            projectile-rails-goto-gemfile]
    ["Go to package"            projectile-rails-goto-package]
    ["Go to routes"             projectile-rails-goto-routes]
    ["Go to schema"             projectile-rails-goto-schema]
    ["Go to seeds"              projectile-rails-goto-seeds]
    ["Go to spec helper"        projectile-rails-goto-spec-helper]
    "--"
    ["Go to current model"      projectile-rails-find-current-model]
    ["Go to current controller" projectile-rails-find-current-controller]
    ["Go to current view"       projectile-rails-find-current-view]
    ["Go to current helper"     projectile-rails-find-current-helper]
    ["Go to current javascript" projectile-rails-find-current-javascript]
    ["Go to current stylesheet" projectile-rails-find-current-stylesheet]
    ["Go to current spec"       projectile-rails-find-current-spec]
    ["Go to current test"       projectile-rails-find-current-test]
    ["Go to current migration"  projectile-rails-find-current-migration]
    ["Go to current fixture"    projectile-rails-find-current-fixture]
    ["Go to current serializer" projectile-rails-find-current-serializer]
    "--"
    ["Extract to partial"       projectile-rails-extract-region]
    "--"
    ["Run console"              projectile-rails-console]
    ["Run dbconsole"            projectile-rails-dbconsole]
    ["Run server"               projectile-rails-server]
    ["Run rake"                 projectile-rails-rake]
    ["Run rails generate"       projectile-rails-generate]
    ["Run rails destroy"        projectile-rails-destroy]))

;;;###autoload
(define-minor-mode projectile-rails-mode
  "Rails mode based on projectile

\\{projectile-rails-mode-map}"
  :init-value nil
  :lighter " Rails"
  (when projectile-rails-mode
    (and projectile-rails-add-keywords (projectile-rails-add-keywords-for-file-type))))

;;;###autoload
(defun projectile-rails-on ()
  "Enable `projectile-rails-mode' minor mode if this is a rails project."
  (when (and
         (not (projectile-rails--ignore-buffer-p))
         (projectile-project-p)
         (projectile-rails-root))
    (projectile-rails-mode +1)))

;;;###autoload
(define-globalized-minor-mode projectile-rails-global-mode
  projectile-rails-mode
  projectile-rails-on)

(add-hook 'projectile-rails-mode-hook #'projectile-rails-setup-auto-insert-maybe)

(defun projectile-rails-off ()
  "Disable `projectile-rails-mode' minor mode."
  (projectile-rails-mode -1))

(defun projectile-rails-server-compilation-filter ()
  (projectile-rails-server-make-buttons)
  (when projectile-rails-server-mode-ansi-colors
    (projectile-rails-apply-ansi-color)))

(define-derived-mode projectile-rails-server-mode compilation-mode "Projectile Rails Server"
  "Compilation mode for running rails server used by `projectile-rails'.

Killing the buffer will terminate to server's process."
  (set (make-local-variable 'compilation-error-regexp-alist) (list 'ruby-Test::Unit))
  (add-hook 'compilation-filter-hook 'projectile-rails-server-compilation-filter nil t)
  (add-hook 'kill-buffer-hook 'projectile-rails-server-terminate t t)
  (add-hook 'kill-emacs-hook 'projectile-rails-server-terminate t t)

  ;; Last, because the lines that it deletes move the new output, whose start
  ;; the other functions read from `compilation-filter-start'
  (add-hook 'compilation-filter-hook 'comint-truncate-buffer t t)

  (setq-local compilation-scroll-output  t
              comint-buffer-maximum-size projectile-rails-compilation-buffer-maximum-size)

  (projectile-rails-mode +1)
  (read-only-mode -1))

(defvar projectile-rails-compilation-mode-map
  (let ((map (make-sparse-keymap)))
    (set-keymap-parent map comint-mode-map)
    (define-key map (kbd "C-c C-k") 'kill-compilation)
    map)
  "Keymap for `projectile-rails-compilation-mode' while the command runs.")

(define-derived-mode projectile-rails-compilation-mode comint-mode "Projectile Rails Compilation"
  "Mode for the output of the rake and rails commands.
It accepts input while the command runs, because a command can ask a
question. After that the buffer is read-only and has the keys of
`compilation-mode'."
  (compilation-shell-minor-mode)
  (setq buffer-read-only nil)
  ;; Keeps the point after the question.
  (setq-local compilation-scroll-output t)
  (add-hook 'compilation-filter-hook 'projectile-rails-apply-ansi-color nil t)
  (add-hook 'compilation-filter-hook 'projectile-rails--watch-for-password-prompt t t)
  (add-hook 'compilation-finish-functions 'projectile-rails--compilation-buffer-stop-input nil t)
  (projectile-rails-mode +1))

(define-derived-mode projectile-rails-generate-mode projectile-rails-compilation-mode "Projectile Rails Generate"
  "Mode for the output of rails generate, with links to the files."
  (add-hook 'compilation-finish-functions 'projectile-rails--generate-buffer-make-buttons nil t))

;; The entries of the discover menus and of the hydras.

(defconst projectile-rails--find-entries
  '(("m" "model"       projectile-rails-find-model)
    ("v" "view"        projectile-rails-find-view)
    ("c" "controller"  projectile-rails-find-controller)
    ("h" "helper"      projectile-rails-find-helper)
    ("l" "lib"         projectile-rails-find-lib)
    ("j" "javascript"  projectile-rails-find-javascript)
    ("w" "component"   projectile-rails-find-component)
    ("s" "stylesheet"  projectile-rails-find-stylesheet)
    ("p" "spec"        projectile-rails-find-spec)
    ("u" "fixture"     projectile-rails-find-fixture)
    ("t" "test"        projectile-rails-find-test)
    ("f" "feature"     projectile-rails-find-feature)
    ("i" "initializer" projectile-rails-find-initializer)
    ("o" "log"         projectile-rails-find-log)
    ("@" "mailer"      projectile-rails-find-mailer)
    ("!" "validator"   projectile-rails-find-validator)
    ("y" "layout"      projectile-rails-find-layout)
    ("n" "migration"   projectile-rails-find-migration)
    ("k" "rake task"   projectile-rails-find-rake-task)
    ("b" "job"         projectile-rails-find-job)
    ("z" "serializer"  projectile-rails-find-serializer)
    ("a" "locale"      projectile-rails-find-locale)
    ("e" "environment" projectile-rails-find-environment)
    ("W" "webpack"     projectile-rails-find-webpack))
  "The finders, as a list of (KEY LABEL COMMAND).")

(defconst projectile-rails--find-current-entries
  '(("M" "model"      projectile-rails-find-current-model)
    ("V" "view"       projectile-rails-find-current-view)
    ("C" "controller" projectile-rails-find-current-controller)
    ("H" "helper"     projectile-rails-find-current-helper)
    ("J" "javascript" projectile-rails-find-current-javascript)
    ("S" "stylesheet" projectile-rails-find-current-stylesheet)
    ("P" "spec"       projectile-rails-find-current-spec)
    ("U" "fixture"    projectile-rails-find-current-fixture)
    ("T" "test"       projectile-rails-find-current-test)
    ("N" "migration"  projectile-rails-find-current-migration)
    ("Z" "serializer" projectile-rails-find-current-serializer))
  "The finders for the current resource, as a list of (KEY LABEL COMMAND).")

(defconst projectile-rails--goto-entries
  '(("f" "file at point" projectile-rails-goto-file-at-point)
    ("g" "Gemfile"       projectile-rails-goto-gemfile)
    ("p" "package"       projectile-rails-goto-package)
    ("r" "routes"        projectile-rails-goto-routes)
    ("d" "schema"        projectile-rails-goto-schema)
    ("s" "seeds"         projectile-rails-goto-seeds)
    ("h" "spec helper"   projectile-rails-goto-spec-helper))
  "The commands that visit a specific file, as a list of (KEY LABEL COMMAND).")

(defconst projectile-rails--run-entries
  '(("r" "rake"      projectile-rails-rake)
    ("c" "console"   projectile-rails-console)
    ("b" "dbconsole" projectile-rails-dbconsole)
    ("s" "server"    projectile-rails-server)
    ("g" "generate"  projectile-rails-generate)
    ("d" "destroy"   projectile-rails-destroy))
  "The commands that run a program, as a list of (KEY LABEL COMMAND).")

(defconst projectile-rails--interact-entries
  '(("x" "extract region" projectile-rails-extract-region))
  "The other commands of the run menu, as a list of (KEY LABEL COMMAND).")

(when (functionp 'discover-add-context-menu)

  ;; https://github.com/mickeynp/discover.el
  (declare-function discover-get-context-menu-command-name nil)

  (defun projectile-rails--discover-find-submenu ()
    (interactive)
    (call-interactively
     (discover-get-context-menu-command-name 'projectile-rails-find)))

  (defun projectile-rails--discover-goto-submenu ()
    (interactive)
    (call-interactively
     (discover-get-context-menu-command-name 'projectile-rails-goto)))

  (defun projectile-rails--discover-run-submenu ()
    (interactive)
    (call-interactively
     (discover-get-context-menu-command-name 'projectile-rails-run)))

  (discover-add-context-menu
   :context-menu '(projectile-rails-mode
                   (description "Mode for Rails projects")
                   (actions
                    ("Available"
                     ("f" "find resources"   projectile-rails--discover-find-submenu)
                     ("g" "goto resources"   projectile-rails--discover-goto-submenu)
                     ("r" "run and interact" projectile-rails--discover-run-submenu))))
   :bind projectile-rails-discover-bind
   :mode 'projectile-rails
   :mode-hook 'projectile-rails-mode-hook)

  (discover-add-context-menu
   :context-menu `(projectile-rails-find
                   (description "Find resources")
                   (actions
                    ("Find a resource" ,@projectile-rails--find-entries)
                    ("Find an associated resource" ,@projectile-rails--find-current-entries)))
   :bind "") ;;accessible only from the main context menu

  (discover-add-context-menu
   :context-menu `(projectile-rails-goto
                   (description "Go to a specific file")
                   (actions
                    ("Go to" ,@projectile-rails--goto-entries)))
   :bind "") ;;accessible only from the main context menu

  (discover-add-context-menu
   :context-menu `(projectile-rails-run
                   (description "Run and interact")
                   (actions
                    ("Run external command" ,@projectile-rails--run-entries)
                    ("Interact" ,@projectile-rails--interact-entries)))
   :bind "")) ;;accessible only from the main context menu

(defun projectile-rails--hydra-heads (entries &optional prefix)
  "Return the hydra heads of ENTRIES, a list of (KEY LABEL COMMAND).
PREFIX goes before the labels."
  (cl-loop for (key label command) in entries
           collect (list key command (concat prefix label))))

;; The definitions are evaluated at load time because `defhydra' cannot be
;; expanded when the package is compiled without hydra.
(when (require 'hydra nil t)
  (eval
   `(progn
      (defhydra hydra-projectile-rails-find (:color blue :columns 8)
        "Find a resources"
        ,@(projectile-rails--hydra-heads projectile-rails--find-entries)
        ,@(projectile-rails--hydra-heads projectile-rails--find-current-entries "current "))

      (defhydra hydra-projectile-rails-goto (:color blue :columns 8)
        "Go to"
        ,@(projectile-rails--hydra-heads projectile-rails--goto-entries))

      (defhydra hydra-projectile-rails-run (:color blue :columns 8)
        "Run external command & interact"
        ,@(projectile-rails--hydra-heads projectile-rails--run-entries)
        ,@(projectile-rails--hydra-heads projectile-rails--interact-entries))

      (defhydra hydra-projectile-rails (:color blue :columns 8)
        "Projectile Rails"
        ("f" hydra-projectile-rails-find/body "Find a resource")
        ("g" hydra-projectile-rails-goto/body "Goto")
        ("r" hydra-projectile-rails-run/body "Run & interact")))
   t))

(provide 'projectile-rails)

;;; projectile-rails.el ends here
