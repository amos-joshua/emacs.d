


;;;;;;;;
;;;; Elpaca Bootstrap

(defvar elpaca-installer-version 0.11)
(defvar elpaca-directory (expand-file-name "elpaca/" user-emacs-directory))
(defvar elpaca-builds-directory (expand-file-name "builds/" elpaca-directory))
(defvar elpaca-repos-directory (expand-file-name "repos/" elpaca-directory))
(defvar elpaca-order '(elpaca :repo "https://github.com/progfolio/elpaca.git"
                              :ref nil :depth 1 :inherit ignore
                              :files (:defaults "elpaca-test.el" (:exclude "extensions"))
                              :build (:not elpaca--activate-package)))
(let* ((repo  (expand-file-name "elpaca/" elpaca-repos-directory))
       (build (expand-file-name "elpaca/" elpaca-builds-directory))
       (order (cdr elpaca-order))
       (default-directory repo))
  (add-to-list 'load-path (if (file-exists-p build) build repo))
  (unless (file-exists-p repo)
    (make-directory repo t)
    (when (<= emacs-major-version 28) (require 'subr-x))
    (condition-case-unless-debug err
        (if-let* ((buffer (pop-to-buffer-same-window "*elpaca-bootstrap*"))
                  ((zerop (apply #'call-process `("git" nil ,buffer t "clone"
                                                  ,@(when-let* ((depth (plist-get order :depth)))
                                                      (list (format "--depth=%d" depth) "--no-single-branch"))
                                                  ,(plist-get order :repo) ,repo))))
                  ((zerop (call-process "git" nil buffer t "checkout"
                                        (or (plist-get order :ref) "--"))))
                  (emacs (concat invocation-directory invocation-name))
                  ((zerop (call-process emacs nil buffer nil "-Q" "-L" "." "--batch"
                                        "--eval" "(byte-recompile-directory \".\" 0 'force)")))
                  ((require 'elpaca))
                  ((elpaca-generate-autoloads "elpaca" repo)))
            (progn (message "%s" (buffer-string)) (kill-buffer buffer))
          (error "%s" (with-current-buffer buffer (buffer-string))))
      ((error) (warn "%s" err) (delete-directory repo 'recursive))))
  (unless (require 'elpaca-autoloads nil t)
    (require 'elpaca)
    (elpaca-generate-autoloads "elpaca" repo)
    (let ((load-source-file-function nil)) (load "./elpaca-autoloads"))))
(add-hook 'after-init-hook #'elpaca-process-queues)
(elpaca `(,@elpaca-order))





;;;;;;;;;
;; Install use-package

(elpaca elpaca-use-package
  ;; Enable :elpaca use-package keyword.
  (elpaca-use-package-mode)
  ;; Assume :elpaca t unless otherwise specified.
  (setq elpaca-use-package-by-default t))





;;;;;;;;;;;;;;;;;;
;; Packages

;; Tell elpaca to install and update the transient package
(use-package transient
  :ensure t)

(use-package magit
  :defer t
  :bind
  ("C-x g" . magit-status)
  :config
  (setq magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
  (define-key magit-status-mode-map (kbd "M-1") nil)
  (define-key magit-status-mode-map (kbd "M-2") nil)
  (define-key magit-status-mode-map (kbd "M-3") nil)
  (define-key magit-status-mode-map (kbd "M-4") nil)
  (define-key magit-status-mode-map (kbd "M-5") nil)
  (define-key magit-status-mode-map (kbd "M-6") nil)
  (define-key magit-status-mode-map (kbd "M-7") nil)
  (define-key magit-status-mode-map (kbd "M-8") nil)
  (define-key magit-status-mode-map (kbd "M-9") nil)
  )


(use-package atom-one-dark-theme
  :ensure t
  (:host github :repo "jonathanchu/atom-one-dark-theme")
  :config
  (load-theme 'atom-one-dark t))


(use-package winum
  :ensure t
  (:host github :repo "deb0ch/emacs-winum")
  :config
  (winum-mode)
  )


(use-package timelines-md
  :ensure t
  ;; Point elpaca to your github repo
  (:host github :repo "amos-joshua/emacs-timelines-md")
  :bind
  ;; Set the keybinding for the function
  ("C-c d" . insert-current-date))

(use-package treemacs
  :ensure t
  :config
  (setq treemacs-width 30)
  ("M-t" . treepersp-go-to-treemacs)
  ("C-M-t" . treemacs)
  (treemacs-resize-icons 18)
)

(use-package perspective
  :ensure t
  (:host github :repo "nex3/perspective-el")
  :bind
  :config
  (persp-mode)
  )

(use-package kubed
  :ensure t
  (:host github :repo "emacsmirror/kubed")
  :bind
  :config
  )

(use-package treemacs-perspective 
  :after (treemacs perspective)
  :ensure t
  :config (treemacs-set-scope-type 'Perspectives))

(use-package treepersp
  :elpaca (:repo "/home/amos/Projects/emacs-treepersp" :main "treepersp.el")
  :after (treemacs perspective)
  :commands (treepersp-switch-prefix treepersp-clear-prefix treepersp-test-install)
  :config
  ;; Package is now loaded and configured
  )


(use-package lsp-mode
  :init
  (setq lsp-keymap-prefix "C-c l")
  :hook (
         (python-mode . lsp)
         (terraform-mode . lsp)
         (typescript-ts-mode . lsp)
         (tsx-ts-mode . lsp)
         )
  :config
  (setq lsp-pylsp-server-command
        '("~/.pyenv/versions/emacs-lsp/bin/pylsp"))
  (setq lsp-terraform-server "terraform-ls")
  :commands (lsp lsp-deferred)
  )

;; optionally
(use-package lsp-ui
  :after lsp-mode
  :commands (lsp-ui-mode)
  :bind
  ;; Binds for lsp-ui commands
  ("C-c l l" . lsp-ui-peek-diagnostics-at-point)
  ("C-c l n" . lsp-ui-peek-diagnostics-next)
  ("C-c l p" . lsp-ui-peek-diagnostics-prev)
  :hook (lsp-mode-hook . lsp-ui-mode)
  :config

  (setq lsp-ui-sideline-enable t
      lsp-ui-sideline-show-hover t
      lsp-ui-sideline-update-mode 'point)

  ;; don't show docstring warnings
  (setq lsp-pylsp-plugins-pydocstyle-enabled nil)
  ;; Disable certain checks
   (setq lsp-pylsp-plugins-pycodestyle-enabled t
         lsp-pylsp-plugins-pycodestyle-ignore ["E501"] ;; long lines
         )
)

(use-package lsp-treemacs :commands lsp-treemacs-errors-list)
(use-package dap-mode)
;; (use-package dap-LANGUAGE) to load the dap adapter for your language


(use-package corfu
  :init
  (global-corfu-mode)
  :config
  (setq corfu-auto t)
  (setq corfu-auto-delay 0.0)
  (setq corfu-auto-prefix 1)
  )


(use-package vterm
  :ensure t
  :commands vterm
  :config
  (setq vterm-buffer-name-string "vterm: %s"))

;;;;;;
;; Language modes
(use-package terraform-mode
  :init
  :config
  )

;;;;;;;
;; Terraform environment
;; bootstrap with:
;;   - manual install of terraform-ls (https://github.com/hashicorp/terraform-ls)

;;;;;;;
;; Python environment
;; bootstrap with:
;;   pyenv virtualenv 3.12.7 emacs-lsp
;;   pyenv activate emacs-lsp
;;   pip install 'python-lsp-server[all]'
;;   pip install pylsp-mypy
;;   pip install pylsp-rope
;;   pip install isort
;;   pip install black


;;;;;;;;;;;;;;;;;;
;; Tree-sitter Configuration
;; Automatically installs grammars and enables -ts- modes (Emacs 29+)

(use-package treesit-auto
  :ensure t
  :custom
  ;; 't' means install grammars automatically without prompting (recommended to fix your error)
  ;; 'prompt' means ask before installing each grammar
  (treesit-auto-install 't)
  :config
  ;; Automatically add Tree-sitter modes to auto-mode-alist
  (treesit-auto-add-to-auto-mode-alist 'all)
  ;; Enable the global minor mode to manage installation and mode switching
  (global-treesit-auto-mode))

;;;;;;
;; bind

(menu-bar-mode -1)
(tool-bar-mode 0)
(scroll-bar-mode 0)
(fringe-mode 0)

(transient-mark-mode 0)
(column-number-mode 1)
(defalias 'yes-or-no-p 'y-or-n-p)
(set-variable 'show-trailing-whitepsace 1)
(setq-default indent-tabs-mode nil)
(setq-default c-basic-offset 4)



;;;;;;
;; files changed on disk

(setq auto-revert-use-notify t)
(global-auto-revert-mode 0)

;; Hook to prompt instead
(defun my/check-file-changes ()
  (when (and buffer-file-name
             (file-exists-p buffer-file-name)
             (not (verify-visited-file-modtime (current-buffer))))
    (when (y-or-n-p (format "File %s changed on disk. Reload? "
                            (file-name-nondirectory buffer-file-name)))
      (revert-buffer :ignore-auto :noconfirm))))
(add-hook 'focus-in-hook #'my/check-file-changes)
(add-hook 'after-save-hook #'my/check-file-changes)

(defun my/reload-file-if-changed ()
  "Check if the current buffer’s file has changed on disk.
If so, prompt to reload it."
  (interactive)
  (if (not buffer-file-name)
      (message "This buffer is not visiting a file.")
    (if (not (verify-visited-file-modtime (current-buffer)))
        (when (y-or-n-p (format "File %s changed on disk. Reload? "
                                (file-name-nondirectory buffer-file-name)))
          (revert-buffer :ignore-auto :noconfirm)
          (message "Reloaded %s" buffer-file-name))
      (message "No changes detected for %s" buffer-file-name))))


;;;;;;;
;; prompt in the minibuffer

(setq use-dialog-box nil)
(setq use-file-dialog nil)
(fset 'yes-or-no-p 'y-or-n-p)

;;;;;;;
;; Global keys
(global-set-key (kbd "M-1") 'winum-select-window-1)
(global-set-key (kbd "M-2") 'winum-select-window-2)
(global-set-key (kbd "M-3") 'winum-select-window-3)
(global-set-key (kbd "M-4") 'winum-select-window-4)
(global-set-key (kbd "M-5") 'winum-select-window-5)
(global-set-key (kbd "M-6") 'winum-select-window-6)
(global-set-key (kbd "M-7") 'winum-select-window-7)



(global-set-key (kbd "C-x x 0") (lambda () (interactive) (treepersp-switch-prefix "0")))
(global-set-key (kbd "C-x x 1") (lambda () (interactive) (treepersp-switch-prefix "1")))
(global-set-key (kbd "C-x x 2") (lambda () (interactive) (treepersp-switch-prefix "2")))
(global-set-key (kbd "C-x x 3") (lambda () (interactive) (treepersp-switch-prefix "3")))
(global-set-key (kbd "C-x x 4") (lambda () (interactive) (treepersp-switch-prefix "4")))
(global-set-key (kbd "C-x x 5") (lambda () (interactive) (treepersp-switch-prefix "5")))
(global-set-key (kbd "C-x x 6") (lambda () (interactive) (treepersp-switch-prefix "6")))
(global-set-key (kbd "C-x x 7") (lambda () (interactive) (treepersp-switch-prefix "7")))
(global-set-key (kbd "C-x x 8") (lambda () (interactive) (treepersp-switch-prefix "8")))
(global-set-key (kbd "C-x x 9") (lambda () (interactive) (treepersp-switch-prefix "9")))

(global-set-key (kbd "M-t") 'treepersp-go-to-treemacs)
(global-set-key (kbd "C-M-t") 'treemacs)
(global-set-key (kbd "C-c k") 'kubed-prefix-map)


(global-set-key (kbd "C-x C-r") #'my/reload-file-if-changed)
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(window-numbering vue-mode typescript-mode terraform-mode protobuf-mode projectile php-mode persp-mode magit lsp-dart kubed flycheck dockerfile-mode docker-compose-mode company cmake-mode atom-dark-theme apache-mode aidev-mode)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
