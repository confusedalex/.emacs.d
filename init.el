;;; -*- lexical-binding: t; -*-

(setq use-package-always-ensure t)

(with-eval-after-load 'package
  (add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t))

(defvar os-linux (string-equal system-type "gnu/linux") "Running on Linux.")
(defvar os-macos (string-equal system-type "darwin") "Running on macOS.")
(defvar is-work (string= system-name "avin5K0B2K4"))

(cond
 (os-linux (defvar my/font-height 110 "The default font height for Emacs on Linux (in 1/10th points)."))
 (os-macos (defvar my/font-height 180 "The default font height for Emacs on macOS (in 1/10th points)."))
 (t (defvar my/font-height 110 "The default font height for Emacs on Windows and other systems (in 1/10th points).")))

(when os-macos
  (set-fontset-font t nil "SF Pro Display" nil 'append)

  (setq mac-command-modifier 'meta)
  (setq mac-option-modifier 'none)

  (add-to-list 'default-frame-alist '(ns-transparent-titlebar . t))
  (add-to-list 'default-frame-alist '(ns-appearance . dark))
  (add-to-list 'default-frame-alist '(undecorated-round . t))
  (add-to-list 'load-path "/opt/homebrew/share/emacs/site-lisp/mu/mu4e")
  (setq mu4e-mu-binary "/opt/homebrew/bin/mu")
  )

(use-package exec-path-from-shell
  :config
  (exec-path-from-shell-initialize))

(when os-linux
  (add-to-list 'default-frame-alist '(undecorated . t))
  )

(use-package emacs
  :init
  (tool-bar-mode -1)
  (menu-bar-mode -1)
  (scroll-bar-mode -1)
  :custom
  (auto-save-visited-mode 1)
  (make-backup-files nil)
  (global-auto-revert-mode t)
  (repeat-mode t)
  (help-window-select t)
  (help-window-keep-selected t)
  (shr-use-colors nil)
  (shr-use-fonts nil )
  (save-interprogram-paste-before-kill t)
  (kill-do-not-save-duplicates t) 
  (show-paren-delay 0.05)
  (delete-by-moving-to-trash t)                   ;; Move deleted files to the trash instead of permanently deleting them.
  (delete-selection-mode 1)                       ;; Enable replacing selected text with typed text.
  (inhibit-startup-message t)                     ;; Disable the startup message when Emacs launches.
  (tab-always-indent 'complete)                   ;; Make the TAB key complete text instead of just indenting.
  
  (display-line-numbers-type 'visual)             ;; Use relative line numbering in programming modes.
  (use-short-answers t)                           ;; y/n instead of yes/no
  
  (auth-sources '("~/.emacs.d/.authinfo.gpg" "~/.authinfo"))
  
  (scroll-conservatively 101)
  (pixel-scroll-precision-mode t) 
  
  (set-default-coding-systems 'utf-8)             ;; utf-8
  (redisplay-skip-fontification-on-input t)       ;; Only syntax-highlight when I stopped typing
  (read-process-output-max (* 4 1024 1024)) ; 4MB
  
  ;; save your last position in file
  ;; https://www.emacswiki.org/emacs/SavePlace
  (save-place-mode 1)
  
  (indent-tabs-mode nil)
  (tab-width 2)
    (enable-recursive-minibuffers t)
    ;; Hide commands in M-x which do not work in the current mode.  Vertico
    ;; commands are hidden in normal buffers. This setting is useful beyond
    ;; Vertico.
    (read-extended-command-predicate #'command-completion-default-include-p)
    ;; Do not allow the cursor in the minibuffer prompt
    (minibuffer-prompt-properties
     '(read-only t cursor-intangible t face minibuffer-prompt))
  :bind
  ("C-+" . text-scale-increase)
  ("C-_" . text-scale-decrease)
  ("<C-wheel-up>" . text-scale-increase)
  ("<C-wheel-down>" . text-scale-decrease)
  ("C-x k" . kill-current-buffer)
  :hook
  (prog-mode . display-line-numbers-mode)
  (text-mode . display-line-numbers-mode)
  )

(use-package ef-themes
  :config
  (load-theme 'ef-dream t)
  )

(use-package dired
  :ensure nil
  :init
  (require 'dired-x)
  :bind
  (:map dired-mode-map
	("M-." . dired-omit-mode)) ;; toggle using Command-Shift-.  same as macOS Finder
  :hook
  (dired-mode . dired-omit-mode)
  (dired-mode . dired-hide-details-mode)
  :config
  (setq dired-omit-files
      (concat dired-omit-files "\\|^\\..+$"))
  :custom
  (dired-dwim-target t)
  (dired-recursive-copies 'always)
  (dired-create-destination-dirs 'ask)   
  (dired-clean-confirm-killing-deleted-buffers nil)
  (dired-make-directory-clickable t)
  (dired-mouse-drag-files t)
  (dired-kill-when-opening-new-dired-buffer t)
  )

(use-package dired-preview)

(use-package date2name
  :after org
  :custom
  (date2name-default-separation-character " "))

(use-package filetags)

(use-package snake
  :ensure nil
  :bind
  (:map snake-mode-map
   ("w" . snake-move-up)
   ("a" . snake-move-left)
   ("s" . snake-move-down)
   ("d" . snake-move-right)
   )
  )

(set-face-attribute 'default nil :family "Ioskeley Mono Nerd Font" :height my/font-height)
(set-face-attribute 'variable-pitch nil :family "IoskeleyMonoNerdFont" :height 1.5)

(add-to-list 'display-buffer-alist                                                      
             '("\\`\\*\\(Warnings\\|Compile-Log\\)\\*\\'"                               
               (display-buffer-no-window)                                               
               (allow-no-window . t)))

(use-package doom-modeline
  :hook (after-init . doom-modeline-mode))

(use-package nerd-icons)

(use-package nerd-icons-completion
  :after marginalia
  :config
  (add-hook 'marginalia-mode-hook #'nerd-icons-completion-marginalia-setup))

(use-package nerd-icons-corfu
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(use-package nerd-icons-dired
  :hook
  (dired-mode . nerd-icons-dired-mode))

(use-package rainbow-delimiters
  :defer t
  :hook
  (prog-mode . rainbow-delimiters-mode))

(use-package olivetti
  :custom
  (olivetti-body-width 82)
  (olivetti-style nil)
  :bind ("C-c z" . olivetti-mode))

(use-package dashboard
  :config
  (dashboard-setup-startup-hook))

(use-package isearch
	:ensure nil
	:bind
	(:map isearch-mode-map
	      ("C-." . isearch-forward-thing-at-point))
	:custom
	(lazy-count-prefix-format "(%s/%s) ")
	(isearch-lazy-count t)
	(isearch-allow-motion t)
	(isearch-allow-scroll t)
	(isearch-repeat-on-direction-change t)
	(isearch-wrap-pause 'no-ding)
	)

(use-package which-key
  :ensure nil
  :hook
  (after-init . which-key-mode))

(use-package savehist
  :ensure nil
  :hook (after-init . savehist-mode))

(use-package vertico
  :defer t
  :commands vertico-mode
  :hook (after-init . vertico-mode))

(use-package marginalia
  :commands (marginalia-mode marginalia-cycle)
  :hook (after-init . marginalia-mode))

(use-package consult
  :defer t
  :hook (completion-list-mode . consult-preview-at-point-mode)
  :bind
  (
   ("C-x b" . consult-buffer)
   ("M-y"   . consult-yank-pop)
   ("M-s f" . consult-fd)
   ("M-s c" . (lambda() (interactive)(find-file "~/.emacs.d/README.org")))
   ("M-s g" . consult-ripgrep)
   ("M-s h" . consult-info)
   ("M-s r" . consult-recent-file)
   ("M-s t" . consult-theme)
   ("M-s s" . consult-line)
   ("M-s l" . consult-line)
   )
  :init
  ;; Enhance register preview with thin lines and no mode line.
  (advice-add #'register-preview :override #'consult-register-window)

  ;; Use Consult for xref locations with a preview feature.
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  ;; reduce some delays so it feels faster
  (setq consult-async-input-debounce 0.05)
  (setq consult-async-input-throttle 0.1)
  (setq consult-async-refresh-delay 0.05)
  )

(use-package disproject
  :bind (("C-c p" . disproject-dispatch)))

(use-package project
  :custom
  (project-vc-extra-root-markers '("package.json")))

(use-package envrc
  :hook (after-init . envrc-global-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless partial-completion basic))
  (completion-category-defaults nil)
  (completion-category-overrides nil))

(use-package cape
  :init
  (advice-add #'lsp-completion-at-point :around #'cape-wrap-noninterruptible)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev) ;; Complete word from current buffers
  (add-to-list 'completion-at-point-functions #'cape-file) ;; Path completion
  (add-to-list 'completion-at-point-functions #'cape-elisp-block) ;; Complete elisp in Org or Markdown mode
  )

(use-package corfu
  :after orderless
  :hook
  (after-init . global-corfu-mode)
  :custom
  (corfu-cycle t)           ;; Enable cycling for `corfu-next/previous'
  (corfu-preselect 'prompt) ;; Always preselect the prompt
  (corfu-auto t)            ;; Enables auto-completion
  (corfu-auto-trigger ".")            ;; Enables auto-completion
  (corfu-popupinfo-mode t)  ;; Enable popup information
  (corfu-popupinfo-delay '(0.25 . 0.1)) ;; Lowers the delay of popup appearance
  (corfu-auto-delay 0.1)    ;; lower delay for completion
  
  (completion-ignore-case t)

  (text-mode-ispell-word-completion nil) ;; Disable Ispell completion
)

(use-package vundo
  :custom
  (vundo-glyph-alist vundo-unicode-symbols))

(use-package smerge-mode
  :bind
  (:repeat-map smerge-repeat-map
               ("[" . smerge-prev)
               ("]" . smerge-next)
               ("n" . smerge-next)
               ("p" . smerge-prev)

               ("RET" . smerge-keep-current)
               ("a" . smerge-keep-all)
               ("b" . smerge-keep-base)
               ("l" . smerge-keep-lower)
               ("u" . smerge-keep-upper)

               ("E" . smerge-ediff)
               ("r" . smerge-resolve)
               ("R" . smerge-refine))
  :init
  (setq smerge-command-prefix (kbd "C-c v"))
  )

(use-package magit
  :bind ("C-c g" . 'magit-status)
  :config
  (transient-replace-suffix 'magit-commit 'magit-commit-autofixup
    '("x" "Absorb changes" magit-commit-absorb)))

(use-package diff-hl
  :hook ((dired-mode         . diff-hl-dired-mode-unless-remote)
         (magit-pre-refresh  . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)
  )

(use-package mise
  :if (executable-find "mise")
  :hook (after-init . global-mise-mode)
  )

(use-package forge
  :after magit)

(use-package majutsu
  :vc (:url "https://github.com/0WD0/majutsu"
       :rev :newest))

(use-package comment-dwim-2
  :bind
  ("M-;" . comment-dwim-2))

(use-package no-littering)

(use-package expreg
  :bind (("C-=" . expreg-expand)
         ("C--" . expreg-contract)
         (:repeat-map expreg-repeat-map
                      ("=" .  expreg-expand)
                      ("-" .  expreg-contract)))
  )

(use-package tramp
  :custom
  (remote-file-name-inhibit-locks t)
  (tramp-use-scp-direct-remote-copying t)
  (remote-file-name-inhibit-auto-save-visited t))

(use-package tramp-rpc
  :vc (:url "https://github.com/ArthurHeymans/emacs-tramp-rpc" :rev :newest :lisp-dir "lisp")
  :custom
  (tramp-rpc-deploy-git-build-policy 'release))

(use-package smartparens
  :hook (prog-mode text-mode markdown-mode) ;; add `smartparens-mode` to these hooks
  :config
  (require 'smartparens-config))

(use-package lsp-mode
  :commands lsp lsp-deferred
  :defer t
  :init
  (defun my/lsp-mode-setup-completion ()
    (setf (alist-get 'styles (alist-get 'lsp-capf completion-category-defaults))
          '(orderless))) ;; Configure orderless
  :custom
  (lsp-completion-provider :none)       ; Using Corfu as the provider
  (lsp-keymap-prefix "C-c l")           ; Prefix for LSP actions
  (lsp-log-io nil)
  (lsp-signature-render-documentation nil)
  (lsp-eldoc-enable-hover nil)
  (lsp-auto-execute-action nil) ; don't automatically run first code action
  (lsp-enable-file-watchers nil)
  :hook (
         (nix-ts-mode . lsp-deferred)
		     (python-ts-mode . lsp-deferred)
		     (dart-mode . lsp-deferred)
		     (go-mode . lsp-deferred)
		     (typescript-ts-mode . lsp-deferred)
		     (tsx-ts-mode . lsp-deferred)
         (lsp-mode . lsp-enable-which-key-integration)
         (lsp-completion-mode . my/lsp-mode-setup-completion))
  )

(use-package lsp-ui
  :custom
  (lsp-ui-sideline-enable t)
  (lsp-ui-sideline-show-diagnostics nil)
  (lsp-ui-sideline-show-hover nil)
  :commands lsp-ui-mode)

(use-package lsp-dart
  :custom
  (lsp-dart-flutter-widget-guides nil))

(use-package lsp-biome
  :vc (:url "https://github.com/cxa/lsp-biome" :rev :newest)

  :preface
  (defun my/lsp-biome-active-hook ()
    (setq-local apheleia-formatter '(biome)))
  
  :config
  (add-hook 'lsp-biome-active-hook #'my/lsp-biome-active-hook)
  )

(use-package flycheck
  :bind (:map flycheck-mode-map
              ("M-n" . flycheck-next-error)
              ("M-p" . flycheck-previous-error))
  :hook ((prog-mode  . flycheck-mode)
         (after-init . global-flycheck-annotate-mode))
  :custom
  (flycheck-annotate-background t)
  (flycheck-annotate-other-lines-style nil)
  )

(use-package agent-shell)

(use-package eca
  :vc (:url "https://github.com/editor-code-assistant/eca-emacs" :rev :newest)
  :hook (eca-chat-mode . (lambda ()
                           (setq-local auto-window-vscroll nil)
                           (setq-local scroll-conservatively 101))))

(use-package apheleia
  :hook (prog-mode . apheleia-global-mode))

(use-package dart-mode
  :defer t
  :hook (dart-mode . flutter-test-mode))

(use-package flutter
  :after dart-mode
  :bind (:map dart-mode-map
              ("C-M-x" . #'flutter-run-or-hot-reload))
  )

 (defun flutter-launch-emulator (emulator-id)
  "Launches the emulator with the given ID."
  (interactive
   (list (completing-read "Emulator: " (flutter--emulators))))
  (shell-command (format "flutter emulators --launch %s" emulator-id))
  )

(defun flutter--emulators ()
  "Return an list of emulators."
  (string-lines (shell-command-to-string "emulator -list-avds") t)
  )

(use-package fish-mode
  :defer t
  :mode (
         ("\\.fish\\'" . fish-mode))
  )

(use-package go-mode)

(use-package kdl-mode
  :mode ("\\.kdl\\'"))

(use-package kotlin-ts-mode
  :vc (:url "https://gitlab.com/bricka/emacs-kotlin-ts-mode" :rev :newest)
  :mode "\\.kt\\'"
  )

(use-package auctex
  :hook
  (LaTeX-mode . TeX-source-correlate-mode) ;; jump between source and preview
  :custom
  (TeX-auto-save t)
  (TeX-parse-self t)
  (TeX-master nil) ;; ask for master file
  (TeX-view-program-selection '((output-pdf "PDF Tools")))
  )
(use-package cdlatex)
(use-package reftex)

(use-package nix-mode
  :mode "\\.nix$"
  :hook (nix-mode . lsp-deferred))

(use-package lsp-nix
  :after (lsp-mode)
  :custom
  (lsp-nix-nil-formatter ["nixfmt"]))

(use-package pdf-tools
  :init
  (pdf-tools-install)
  (pdf-loader-install)
  )

(use-package prisma-mode
  :vc (:url "https://github.com/pimeys/emacs-prisma-mode" :rev :newest))

(use-package treesit-auto
  :unless os-macos
  :config
  (global-treesit-auto-mode)
  :mode (("\\.tsx\\'" . tsx-ts-mode)
         ("\\.ts\\'" . typescript-ts-mode)))

(use-package yaml-mode
  :defer t
  :mode (
         ("\\.yml\\'" . yaml-mode))
  )

(use-package org
  :hook
  ((org-mode . org-indent-mode)
   (org-mode . visual-line-mode))
  :bind
  (
   ("C-c l" . org-store-link)
   ("C-c a" . org-agenda)
   ("C-c c" . org-capture)
   ("C-c e" . org-export-dispatch)
   ("C-c n h" . (lambda() (interactive)(find-file "~/persist/org/hardware.org")))
   ("C-c n j" . (lambda() (interactive)(find-file "~/persist/org/journal.org.gpg")))
   ("C-c n n" . (lambda() (interactive)(find-file "~/persist/org/notes.org")))
   ("C-c n w" . (lambda() (interactive)(find-file "~/persist/org/work.org")))

   ("C-c A" . org-archive-subtree-default)
   ("C-c f" . consult-org-heading)
   ("C-c h" . org-toggle-heading)
   ("C-c o" . org-set-property)
   ("C-c r" . org-refile)
   ("C-c t" . org-todo)
   
   ;; Org subtree
   ("C-c N" . org-narrow-to-subtree)
   ("C-c W" . widen)
   ("C-c S" . org-sort)
   )
  :custom
  (org-directory "~/persist/org/")
  (org-agenda-files
   (mapcar (lambda (f) (expand-file-name f org-directory))
           '("notes.org" "inbox.org" "work.org")))
  (org-ellipsis "⤵")
  
  (org-fold-catch-invisible-edits 'error) ;; error when editing in not folded area

  (global-hi-lock-mode 1)
  (org-todo-keywords
   '((sequence
      "PROJ(p)"  ; State for projects
      "TODO(t)"  ; A task that needs doing & is ready to do
      "STRT(s!)"  ; A task that is in progress
      "WAIT(w@/!)"  ; Something external is holding up this task
      "DELEGATED(g)"  ; Item that's delegate to someone else
      "SOMEDAY(m)"
      "OTHER(o)" ; A task which I isn't my direct or indirect responsibilty
      "|"
      "DONE(d)"  ; Task successfully completed
      "KILL(k@)")) ; Task was cancelled, aborted, or is no longer applicable
   )
  (org-todo-keyword-faces
   '(("DELEGATED" . (:foreground "orange" :weight bold))
     ("WAIT" . (:foreground "orange" :weight bold))))

  (org-log-done 'time) ; Add timestamp when a task is closed
  (org-log-into-drawer t) ;; Log changes into a drawer, so it wont clutter up my entry

  (org-extend-today-until 5) ;; my day ends at 05:00, you have to love org mode for this

  (org-agenda-start-on-weekday nil) ; We don't need to start on a weekday, do we?

  (org-agenda-skip-deadline-prewarning-if-scheduled t) ;; don't show deadlined when it's schedules on the same date
  (org-agenda-tags-todo-honor-ignore-options t) ;; Always honor options
  (org-agenda-skip-scheduled-if-done t) ;; Don't show schedulded items, if done
  (org-agenda-skip-scheduled-if-deadline-is-shown t) ;; don't show scheduled if deadlined on the same day
  (org-agenda-skip-deadline-if-done t) ;; Don't show deadlined items, if done
  (org-agenda-todo-ignore-scheduled 'all) ;; Don't show schedulded dates in global TODO list
  (org-agenda-skip-timestamp-if-deadline-is-shown t)

  (org-agenda-time-grid
   '((today require-timed remove-match)
     (000 1200 1600 2400)
     "  " "┈┈┈┈┈┈┈┈┈┈┈┈┈"))
  (org-agenda-current-time-string "ᐊ┈┈┈┈┈┈┈┈ now")
  (org-agenda-sort-notime-is-late nil) ;; Show timestamps with no time first

  (org-agenda-window-setup 'current-window)

  (org-return-follows-link t)

  (org-export-with-toc nil)
  (org-html-htmlize-output-type 'css)
  (org-html-head-include-default-style nil)
  (org-html-postamble nil) ;; no postamble
  
  (org-refile-targets
   '((nil :maxlevel . 5)
     (org-agenda-files :maxlevel . 5)) ;; add all agenda files as refile targets
   ;; Without this, completers like ivy/helm are only given the first level of
   ;; each outline candidates. i.e. all the candidates under the "Tasks" heading
   ;; are just "Tasks/". This is unhelpful. We want the full path to each refile
   ;; target! e.g. FILE/Tasks/heading/subheading
   org-refile-use-outline-path 'file
   org-outline-path-complete-in-steps nil)

  (org-tag-alist
   '(;; Places
     ("@home" . ?H)
     ("@work" . ?W)

     ;; Devices
     ("@computer" . ?C)
     ("@phone" . ?P)

     ;; Activities
     ("@planning" . ?n)
     ("@programming" . ?p)
     ("@email" . ?e)
     ("@shopping" . ?g)
     ("@calls" . ?a)
     )
   )
  )

(defun my/org-normalize-all-timestamps ()
  (interactive)
  (save-excursion
    (let ((positions (org-element-map (org-element-parse-buffer) 'timestamp
                       (lambda (timestamp)
                         (org-element-property :begin timestamp)))))
      (dolist (pos (reverse positions))
        (goto-char pos)
        (org-timestamp-up-day 0)      )
      )))

(use-package org
  :config
  (org-clock-persistence-insinuate)
  :custom
  (org-clock-in-resume t)
  (org-clock-into-drawer t)
  (org-clock-out-remove-zero-time-clocks t)
  (org-clock-out-when-done t)
  (org-clock-persist t)
  (org-clock-persist-query-resume nil)
  (org-clock-report-include-clocking-task t)
  )

(setq org-capture-templates
      '(
	      ("p" "Personal")
        ("pt" "Personal todo" entry
         (file+headline "notes.org" "Inbox")
         "* TODO %?\n%i" :prepend t)
        ("pn" "Personal notes" entry
         (file+headline "notes.org" "Inbox")
         "* %u %?\n%i" :prepend t)
        ("B" "Book" entry (file+headline "hardware.org" "Bücher")
         "** TODO %^{ Title }
         %^{AUTHOR}p
         %^{PAGES}p
         %^{RATING}p
         %^{CUSTOM_ID}p
         %^{SERIAL_NUMBER}p
         "
         )
        ("i" "Item" entry (file "hardware.org")
         "* %^{Item name}
         %^{CUSTOM_ID}p
         %^{LOCATION}p
         %^{DESCRIPTION}p
         %^{PURCHASE_DATE}p
         %^{PRICE}p
         %^{SERIAL_NUMBER}p
         %^{LENDING}p
         %^{LEND_DATE}p
         ")
        ("j" "Journal entry" entry (file+datetree "journal.org.gpg") "* %(my/org-journal-timestamp) \n%?")
	      ("b" "Bookmark" entry (file+headline "notes.org" "Bookmarks")
	       "* %(org-cliplink-capture) \n:PROPERTIES:\n:CREATED: %U\n:END:\n")
        ("e" "Email capture" entry (file+headline "notes.org" "Inbox") "* TODO %a")
	      ("a" "Appointment" entry (file+headline "notes.org" "Events") "* %? %^t")
        ("w" "Weight" table-line ( id "e0957b0e-d05e-485d-ad0a-e769287a5fe6" ) " | %^u | %^{Gewicht} |" :prepend t)
        )
      )

(defun my/org-capture-setup-action ()
  (when (equal (plist-get org-capture-plist :key) "j")
    (delete-other-windows)
    (olivetti-mode)
    (refill-mode)
    ))

(add-hook 'org-capture-mode-hook 'my/org-capture-setup-action)

(defun my/org-journal-timestamp ()
  (let ((hour (string-to-number (format-time-string "%H"))))
    (if (< hour 6)
        (format-time-string "%H:%M (%d.%m)")
      (format-time-string "%H:%M"))))

(use-package org-super-agenda
  :after org-agenda
  :defer t
  :config
  (defvar work-files '("/home/alex/persist/org/work.org" "/home/alex/persist/org/google-calendar.org"))
  :custom
  (org-super-agenda-header-map nil)
  (org-super-agenda-mode t)
  (org-agenda-custom-commands
   '(
     ("i" "Inbox" tags-todo "+TODO=\"TODO\""
      ((org-agenda-files (file-expand-wildcards "~/persist/org/inbox.org"))))
     ("a" "3 Day Agenda"
      ((agenda ""
               ((org-agenda-span 3)
                (org-deadline-warning-days 0))) 
       (agenda ""
               ((org-agenda-time-grid nil)
                (org-agenda-entry-types '(:deadline))
                (org-agenda-start-on-weekday nil)
                (org-agenda-start-day "+3d")
                (org-agenda-span 14)
                (org-agenda-show-all-dates nil)
                (org-deadline-warning-days 0)
                (org-agenda-block-separator nil)
                
                (org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                (org-agenda-overriding-header "\nUpcoming deadlines (+14d)\n")))
       (tags-todo "-TODO=\"DELEGATED\""
                  ((org-agenda-overriding-header "")
                   (org-super-agenda-groups
                    '((:name "Started"
			                       :todo "STRT")
	                    (:name "Waiting"
			                       :todo "WAIT")
                      (:name "Inbox"
                             :and (
                             :todo "TODO"
                             :tag "inbox"))
                      (:name "Tasks"
                             :todo "TODO")
                      (:name "Someday"
                             :todo "SOMEDAY")
                      )))))
      ((org-agenda-tag-filter-preset '("-@work" "-gifts"))
       (org-agenda-skip-function-global
        '(org-agenda-skip-entry-if 'todo '("OTHER"))))
      )
     )
   )
  )

(use-package ob-python :ensure nil)

(use-package org
  :custom
  (org-confirm-babel-evaluate nil) ;; don't ask for permission to run
  (org-src-window-setup 'current-window)
  (org-edit-src-persistent-message nil)
  (org-src-fontify-natively t)
  (org-src-preserve-indentation t) ; use the indentation of the major mode
  (org-src-tab-acts-natively t)
  (org-edit-src-content-indentation 0)
  :config
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((plantuml . t)))
  )

(use-package org-cliplink
  :defer t
  :commands (org-cliplink-capture))

;; Nicer list creation
(use-package org-autolist
  :hook (org-mode . org-autolist-mode))

(use-package org-caldav
  :custom
  (org-caldav-inbox (expand-file-name "inbox.org" org-directory))
  )

(when is-work
  (defvar my/work-calendar-cache
    (expand-file-name "~/.cache/evolution/calendar/10f692f1c12d498eb4564175c9ea9cdec55501e3/cache.db")
    "Evolution cache of the Outlook calendar.")
  (defvar my/work-diary-file
    (expand-file-name "work-calendar.diary" user-emacs-directory)
    "Diary file made from the Outlook calendar.")

  (setq diary-file my/work-diary-file
        org-agenda-include-diary t
        icalendar-import-format "%s%l"
        icalendar-import-format-location " (%s)")

  (defun my/work-calendar--exclude-overrides (events)
    "Return EVENTS with an EXDATE in each series for each changed instance.
Outlook stores a moved or changed meeting of a series as a separate
event with a RECURRENCE-ID. Without the EXDATE, icalendar.el shows
the meeting twice: once from the series and once from the changed copy."
    (let ((events (mapcar (lambda (e) (replace-regexp-in-string "\r?\n[ \t]" "" e))
                          events))
          (exdates (make-hash-table :test 'equal)))
      (dolist (e events)
        (when (string-match "^RECURRENCE-ID\\([^:\n]*:[^\r\n]+\\)" e)
          (let ((exdate (concat "EXDATE" (match-string 1 e))))
            (when (string-match "^UID:\\([^\r\n]+\\)" e)
              (push exdate (gethash (match-string 1 e) exdates))))))
      (mapcar (lambda (e)
                (let ((dates (and (not (string-match-p "^RECURRENCE-ID" e))
                                  (string-match "^UID:\\([^\r\n]+\\)" e)
                                  (gethash (match-string 1 e) exdates))))
                  (if (and dates (string-match "^RRULE[^\n]*\n" e))
                      (concat (substring e 0 (match-end 0))
                              (mapconcat (lambda (d) (concat d "\n")) dates)
                              (substring e (match-end 0)))
                    e)))
              events)))

  (defun my/work-calendar-refresh ()
    "Convert the Evolution cache of the Outlook calendar to a diary file."
    (interactive)
    (require 'icalendar)
    (let ((tmp (make-temp-file "work-calendar" nil ".db")))
      (unwind-protect
          (let* ((_ (copy-file my/work-calendar-cache tmp t))
                 (db (sqlite-open tmp))
                 (events (my/work-calendar--exclude-overrides
                          (mapcar #'car (sqlite-select db "SELECT ECacheOBJ FROM ECacheObjects")))))
            (sqlite-close db)
            (when-let ((buf (get-file-buffer my/work-diary-file)))
              (kill-buffer buf))
            (when (file-exists-p my/work-diary-file)
              (delete-file my/work-diary-file)) ; the import appends
            (with-temp-buffer
              (insert "BEGIN:VCALENDAR\nVERSION:2.0\n")
              (dolist (event events) (insert event "\n"))
              (insert "END:VCALENDAR\n")
              (let ((inhibit-message t))
                (icalendar-import-buffer my/work-diary-file t)))
            (when-let ((buf (get-file-buffer my/work-diary-file)))
              (kill-buffer buf))
            (message "Work calendar: %d events" (length events)))
        (delete-file tmp))))

  (run-at-time "1 min" 900 #'my/work-calendar-refresh)

  ;; Org builds each agenda day in a temporary fancy-diary buffer. Do
  ;; not start mise and envrc there: they run external programs and
  ;; made the agenda about one second slower.
  (defun my/temporary-diary-buffer-p ()
    (string= (buffer-name) "*temporary-fancy-diary-buffer*"))
  (defun my/mise-exclude-p ()
    (or (my/temporary-diary-buffer-p) (mise-default-exclude)))
  (with-eval-after-load 'mise
    (setq mise-exclude-predicate #'my/mise-exclude-p))
  (with-eval-after-load 'envrc
    (advice-add 'envrc-global-mode-enable-in-buffer :before-until
                #'my/temporary-diary-buffer-p)))

(use-package org-tempo
  :ensure nil
  :after org
  :config
  (add-to-list 'org-structure-template-alist '("el" . "src emacs-lisp"))
  )

(use-package toc-org
  :commands toc-org-enable
  :hook (org-mode . toc-org-mode))

(use-package htmlize
  :custom
  (org-html-htmlize-output-type 'inline-css))

(use-package ox-html
  :ensure nil
  :after org
  :config
  (defvar my/weasyprint-stylesheet (expand-file-name "css/org.css" org-directory))
  (defvar my/weasyprint-python "/opt/homebrew/opt/weasyprint/libexec/bin/python")
  (defvar my/weasyprint-script (expand-file-name "css/weasyprint-pdf.py" org-directory))

  ;; Author and date line under the title, for HTML and PDF export
  (defun my/org-html-meta-line (output backend info)
    (if (not (and (org-export-derived-backend-p backend 'html)
                  (string-match "<h1 class=\"title\">\\(?:.\\|\n\\)*?</h1>" output)))
        output
      (let* ((end (match-end 0))
             (parts (seq-filter
                     #'org-string-nw-p
                     (list (and (plist-get info :with-author)
                                (org-export-data (plist-get info :author) info))
                           (and (plist-get info :with-date)
                                (org-export-data (org-export-get-date info) info))))))
        (if parts
            (concat (substring output 0 end)
                    (format "\n<p class=\"meta\">%s</p>" (string-join parts " · "))
                    (substring output end))
          output))))
  (add-hook 'org-export-filter-final-output-functions #'my/org-html-meta-line)

  (defun my/weasyprint-css-string (s)
    (concat "\"" (replace-regexp-in-string "[\\\"<]" (lambda (c) (format "\\%x " (aref c 0))) s nil t) "\""))

  ;; #+PDF_HEADER: text replaces the title in the top left of the page header
  (defun my/weasyprint-options (info _backend)
    (let ((header (plist-get info :pdf-header)))
      (plist-put info :html-head
                 (concat
                  (format "<link rel=\"stylesheet\" type=\"text/css\" href=\"file://%s\"/>"
                          my/weasyprint-stylesheet)
                  (when header
                    (format "\n<style>@page { @top-left { content: %s } }</style>"
                            (my/weasyprint-css-string header)))
                  ;; #+OPTIONS: linenum:t, read by weasyprint-pdf.py
                  (when (plist-get info :pdf-line-numbers)
                    "\n<meta name=\"pdf-line-numbers\"/>"))))
    ;; Footnotes go to the page bottom, so no footnote section at the end
    (plist-put info :html-footnotes-section "")
    (plist-put info :html-head-include-scripts nil))

  ;; Footnote text inline, WeasyPrint moves it to the bottom of the page
  (defun my/weasyprint-footnote-reference (ref _contents info)
    (if (org-export-footnote-first-reference-p ref info)
        (format "<span class=\"pdf-footnote\">%s</span>"
                ;; ponytail: drops <p> tags, footnotes with lists or tables lose their layout
                (replace-regexp-in-string
                 "</?p\\(?: [^>]*\\)?>" ""
                 (org-trim (org-export-data
                            (org-export-get-footnote-definition ref info) info))))
      (format "<sup>%d</sup>" (org-export-get-footnote-number ref info))))

  (defun my/weasyprint-compile (html)
    (let ((pdf (concat (string-remove-suffix ".weasyprint.html" html) ".pdf"))
          (log (get-buffer-create "*WeasyPrint Output*")))
      (with-current-buffer log (erase-buffer))
      (if (zerop (call-process my/weasyprint-python nil log nil
                               my/weasyprint-script html pdf))
          (progn (delete-file html) pdf)
        (display-buffer log)
        (user-error "WeasyPrint failed, HTML kept: %s" html))))

  (defun my/org-export-to-weasyprint-pdf (&optional async subtreep visible-only body-only ext-plist)
    (interactive)
    (org-export-to-file 'weasyprint
        (org-export-output-file-name ".weasyprint.html" subtreep)
      async subtreep visible-only body-only ext-plist
      #'my/weasyprint-compile))

  (org-export-define-derived-backend 'weasyprint 'html
    :options-alist '((:pdf-header "PDF_HEADER" nil nil space)
                     (:pdf-line-numbers nil "linenum" nil))
    :translate-alist '((footnote-reference . my/weasyprint-footnote-reference))
    :filters-alist '((:filter-options . my/weasyprint-options))
    :menu-entry
    '(?h 1
         ((?w "As PDF file (WeasyPrint)" my/org-export-to-weasyprint-pdf)
          (?W "As PDF file and open (WeasyPrint)"
              (lambda (a s v b)
                (if a (my/org-export-to-weasyprint-pdf t s v b)
                  (org-open-file (my/org-export-to-weasyprint-pdf nil s v b)))))))))

(with-eval-after-load 'org
  (load (expand-file-name "scaled-clock" user-emacs-directory)))

(use-package wordcloud
  :vc (:url "https://github.com/davep/wordcloud.el" :rev :newest))

(use-package mu4e
  :unless is-work
  :ensure nil
  :bind (("C-x m" . mu4e))
  :init
  (setq mu4e-notification-support t)
  :custom
  (user-mail-address "alex@loll.be")
  (user-full-name "Alexander Loll")
  (mu4e-sent-folder   "/Sent")
  (mu4e-drafts-folder "/Drafts")
  (mu4e-trash-folder  "/Trash")
  (mu4e-get-mail-command "mbsync -a")
  (mu4e-update-interval 300)
  (mu4e-change-filenames-when-moving t)
  (sendmail-program (executable-find "msmtp"))
  (send-mail-function 'message-send-mail-with-sendmail)
  (message-send-mail-function 'message-send-mail-with-sendmail)
  (message-sendmail-envelope-from 'header)
  (message-kill-buffer-on-exit t)
  (mu4e-maildir-shortcuts '(
                            (:maildir "/INBOX" :key ?i)
                            (:maildir "/Sent" :key ?s)
                            (:maildir "/Drafts" :key ?d)
                            (:maildir "/Trash" :key ?t)
                            (:maildir "/Archive" :key ?a)
                            (:maildir "/Politik" :key ?p)
                            (:maildir "/Menschen" :key ?m)
                            ))
  (mail-user-agent 'mu4e-user-agent)
  (read-mail-command 'mu4e)
  (mml-secure-openpgp-encrypt-to-self t)
  (mu4e-view-prefer-plain-text t)
  (mu4e-view-html-renderer 'xwidget)
  :config
  (load-file (expand-file-name "refile.el" user-emacs-directory))
  (defun my/mu4e-unsubscribe ()
    "A quick and dirty function to unsubscribe from mails"
    (interactive)
    (browse-url
             (concat
              (cdr
               (butlast
                (string-to-list
                 (mu4e-fetch-field (mu4e-message-at-point) "List-Unsubscribe"))))
              ))
    (mu4e-headers-mark-for-delete)
    )
  )

(defun my/message-recipients ()
  "Return the email addresses in the To, Cc and Bcc headers."
  (mapcan (lambda (header)
            (when-let* ((value (message-fetch-field header)))
              (delq nil (mapcar #'cadr (mail-extract-address-components value t)))))
          '("To" "Cc" "Bcc")))

(defun my/message-encrypt-or-confirm ()
  "Encrypt if every recipient has a public key, otherwise ask before sending."
  (require 'epa)
  (let* ((context (epg-make-context epa-protocol))
         (missing (seq-remove (lambda (addr) (epg-list-keys context addr))
                              (my/message-recipients))))
    (if (null missing)
        (mml-secure-message-sign-encrypt)
      (unless (yes-or-no-p (format "No key for %s. Send UNENCRYPTED? "
                                   (string-join missing ", ")))
        (user-error "Sending aborted")))))

(add-hook 'message-send-hook #'my/message-encrypt-or-confirm)

(use-package jira
  :if is-work
  :custom
  (jira-base-url "https://dhl.atlassian.net")
  (jira-token-is-personal-access-token nil)
  (jira-api-version 3))

(use-package verb
  :config
  (define-key org-mode-map (kbd "C-c C-r") verb-command-map)
  :custom
  (network-stream-use-client-certificates t)
  )
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
