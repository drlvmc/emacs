;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

;;; ------------------------------------------------------------------
;;; 基础设置
;;; ------------------------------------------------------------------
;; 把 ~/.local/bin 加入可执行文件搜索路径
(add-to-list 'exec-path (expand-file-name "~/.local/bin"))
(setenv "PATH" (concat (expand-file-name "~/.local/bin") ":" (getenv "PATH")))

(setq gc-cons-threshold (* 64 1024 1024)
      read-process-output-max (* 1024 1024)
      inhibit-startup-screen t
      initial-scratch-message nil
      ring-bell-function 'ignore
      sentence-end-double-space nil
      create-lockfiles nil
      make-backup-files nil
      auto-save-default nil
      backup-by-copying t
      version-control t
      delete-old-versions t
      scroll-conservatively 101
      scroll-margin 4
      mouse-wheel-progressive-speed nil
      use-short-answers t
      enable-recursive-minibuffers t)

(set-language-environment "UTF-8")
(set-default-coding-systems 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(prefer-coding-system 'utf-8)

;; 自定义配置单独存放（package.el 等会自动写入）
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file) (load custom-file t))

;; 缩进默认用空格
(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 80)

;; 界面
(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(column-number-mode 1)
(show-paren-mode 1)
(electric-pair-mode 1)
(delete-selection-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(recentf-mode 1)
(global-auto-revert-mode 1)
(global-so-long-mode 1)
(winner-mode 1)
(setq recentf-max-saved-items 200
      restore-window-size 'none)

;; 编程模式显示行号
(setq display-line-numbers-type 'relative)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)

;; 保存脚本时自动加可执行权限
(add-hook 'after-save-hook #'executable-make-buffer-file-executable-if-script-p)

;; 包管理
(require 'use-package)
(setq use-package-always-ensure t
      use-package-expand-minimally t)

;;; ------------------------------------------------------------------
;;; 软件源 (package.el)
;;; ------------------------------------------------------------------
(require 'package)
(setq package-archives
      '(("gnu"          . "https://elpa.gnu.org/packages/")
        ("nongnu"       . "https://elpa.nongnu.org/nongnu/")
        ("melpa"        . "https://melpa.org/packages/")
        ("melpa-stable" . "https://stable.melpa.org/packages/")))
(setq package-archive-priorities
      '(("gnu"          . 30)
        ("nongnu"       . 20)
        ("melpa"        . 10)
        ("melpa-stable" . 5)))
(setq package-native-compile t
      package-vc-install-dependencies t)
(package-initialize)

;;; ------------------------------------------------------------------
;;; 补全 / Minibuffer
;;; ------------------------------------------------------------------
(use-package vertico
  :ensure t
  :init
  (vertico-mode 1))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode 1))

(use-package consult
  :ensure t
  :bind
  (("C-x b"   . consult-buffer)
   ("C-x 4 b" . consult-buffer-other-window)
   ("M-y"     . consult-yank-pop)
   ("M-g g"   . consult-goto-line)
   ("M-g M-g" . consult-goto-line)
   ("M-s r"   . consult-ripgrep)
   ("M-s l"   . consult-line)))

(use-package corfu
  :ensure t
  :init
  (global-corfu-mode 1)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 1)
  (corfu-cycle t)
  (corfu-on-exact-match nil)
  (corfu-quit-no-match 'separator)
  (corfu-preselect 'prompt)
  :config
  (corfu-popupinfo-mode 1))

(use-package cape
  :ensure t
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-keyword)
  (add-hook 'completion-at-point-functions #'cape-file))

(use-package nerd-icons
  :ensure t)

(use-package nerd-icons-corfu
  :ensure t
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(setq completion-ignore-case t
      read-buffer-completion-ignore-case t
      read-file-name-completion-ignore-case t)

;;; ------------------------------------------------------------------
;;; Tree-sitter 辅助
;;; ------------------------------------------------------------------
(require 'treesit nil t)

(setq treesit-font-lock-level 4
      treesit-auto-install-grammar nil)

(defun my-treesit-p (lang)
  "Return non-nil if tree-sitter grammar LANG is available."
  (and (fboundp 'treesit-available-p)
       (treesit-available-p)
       (fboundp 'treesit-language-available-p)
       (car (treesit-language-available-p lang t))))

;;; ------------------------------------------------------------------
;;; Eglot (LSP)
;;; ------------------------------------------------------------------
(use-package eglot
  :ensure nil
  :config
  (setq eglot-autoshutdown t
        eglot-sync-connect nil
        eglot-events-buffer-size 0)
  (add-to-list 'eglot-server-programs
               '((c-mode c-ts-mode c++-mode c++-ts-mode) . ("clangd"))))

;;; ------------------------------------------------------------------
;;; C / C++
;;; ------------------------------------------------------------------
(setq c-basic-offset 4
      c-ts-mode-indent-offset 4
      c-ts-mode-indent-style 'k&r
      c-default-style "k&r"
      c-hanging-comment-ender-p nil)

(defun my-c-common-hook ()
  "Common settings for C and C++ modes."
  (setq-local indent-tabs-mode nil
              tab-width 4
              comment-start "// "
              comment-end ""
              compile-command "make -k ")
  (when (and (not noninteractive)
             (fboundp 'eglot-ensure)
             (executable-find "clangd"))
    (eglot-ensure)))

(use-package cc-mode
  :ensure nil
  :init
  (when (my-treesit-p 'c)
    (add-to-list 'auto-mode-alist '("\\.c\\'" . c-ts-mode)))
  (when (my-treesit-p 'cpp)
    (add-to-list 'auto-mode-alist
                 '("\\.\\(cc\\|cpp\\|cxx\\|hh\\|hpp\\|hxx\\|ipp\\|inl\\)\\'" . c++-ts-mode)))
  :hook
  ((c-mode . my-c-common-hook)
   (c++-mode . my-c-common-hook)
   (c-ts-mode . my-c-common-hook)
   (c++-ts-mode . my-c-common-hook)))

;;; ------------------------------------------------------------------
;;; Lua
;;; ------------------------------------------------------------------
(defun my-lua-hook ()
  "Settings for Lua modes."
  (setq-local indent-tabs-mode nil
              tab-width 4)
  (when (and (not noninteractive)
             (fboundp 'eglot-ensure)
             (executable-find "lua-language-server"))
    (eglot-ensure)))

(when (my-treesit-p 'lua)
  (add-to-list 'interpreter-mode-alist '("lua" . lua-ts-mode)))

(use-package lua-ts-mode
  :ensure nil
  :if (my-treesit-p 'lua)
  :mode ("\\.lua\\'" . lua-ts-mode)
  :hook (lua-ts-mode . my-lua-hook)
  :config
  (setq lua-ts-indent-offset 4
        lua-ts-indent-continuation-lines t))

(unless (my-treesit-p 'lua)
  (use-package lua-mode
    :ensure nil
    :mode ("\\.lua\\'" . lua-mode)
    :hook (lua-mode . my-lua-hook)
    :config
    (setq lua-indent-level 4)))

;;; ------------------------------------------------------------------
;;; Python
;;; ------------------------------------------------------------------
(defun my-python-hook ()
  "Settings for Python modes."
  (setq-local indent-tabs-mode nil
              tab-width 4
              fill-column 88)
  (when (and (not noninteractive)
             (fboundp 'eglot-ensure)
             (or (executable-find "pyright-langserver")
                 (executable-find "pylsp")))
    (eglot-ensure)))

(use-package python
  :ensure nil
  :mode ("\\.py\\'" . python-mode)
  :interpreter ("python3" . python-mode)
  :hook
  ((python-mode . my-python-hook)
   (python-ts-mode . my-python-hook))
  :config
  (setq python-indent-offset 4
        python-indent-guess-indent-offset t
        python-continuation-offset 4
        python-shell-interpreter "python3"
        python-shell-interpreter-args "-i"
        python-fill-docstring-style 'pep-257))

(when (my-treesit-p 'python)
  (add-to-list 'auto-mode-alist '("\\.py\\'" . python-ts-mode))
  (add-to-list 'interpreter-mode-alist '("python[0-9.]*" . python-ts-mode)))

;;; ------------------------------------------------------------------
;;; Shell
;;; ------------------------------------------------------------------
(defun my-sh-hook ()
  "Settings for shell scripts."
  (setq-local indent-tabs-mode nil
              tab-width 2
              sh-basic-offset 2
              sh-indentation 2)
  (when (and (not noninteractive)
             (fboundp 'eglot-ensure)
             (executable-find "bash-language-server"))
    (eglot-ensure)))

(use-package sh-script
  :ensure nil
  :mode (("\\.sh\\'"   . sh-mode)
         ("\\.bash\\'" . sh-mode)
         ("\\.zsh\\'"  . sh-mode)
         ("\\.ksh\\'"  . sh-mode))
  :hook
  ((sh-mode . my-sh-hook)
   (bash-ts-mode . my-sh-hook)
   (sh-base-mode . my-sh-hook))
  :config
  (setq sh-basic-offset 2
        sh-indentation 2
        sh-heredoc-indent t))

(when (my-treesit-p 'bash)
  (add-to-list 'auto-mode-alist '("\\.sh\\'" . bash-ts-mode))
  (add-to-list 'auto-mode-alist '("\\.bash\\'" . bash-ts-mode))
  (add-to-list 'interpreter-mode-alist '("r?bash2?" . bash-ts-mode)))

;;; ------------------------------------------------------------------
;;; 主题
;;; ------------------------------------------------------------------
(use-package catppuccin-theme
  :ensure t
  :init
  (setq catppuccin-flavor 'mocha
        catppuccin-highlight-matches t
        catppuccin-italic-comments t)
  :config
  (load-theme 'catppuccin t))

;;; ------------------------------------------------------------------
;;; 字体
;;; ------------------------------------------------------------------
(defvar my-font-size 120
  "Default font height (1/10 pt).")

(defun my-apply-fonts (&optional frame)
  "Set English and Chinese fonts for graphical FRAME."
  (let ((frame (or frame (selected-frame))))
    (when (display-graphic-p frame)
      (let ((en "RobotoMono Nerd Font Mono")
            (cn "Maple Mono NF CN"))
        ;; 英文：默认字体 / 等宽字体
        (set-face-attribute 'default frame :family en :height my-font-size)
        (set-face-attribute 'fixed-pitch frame :family en :height my-font-size)
        ;; 中文：CJK 字符集回退到 Maple Mono NF CN
        (dolist (charset '(han cjk-misc bopomofo))
          (set-fontset-font t charset (font-spec :family cn)))))))

(add-hook 'after-init-hook #'my-apply-fonts)
(add-hook 'server-after-make-frame-hook #'my-apply-fonts)

;;; ------------------------------------------------------------------
;;; 其他
;;; ------------------------------------------------------------------
(use-package which-key
  :ensure nil
  :config
  (which-key-setup-side-window-bottom)
  (which-key-mode 1))

(provide 'init)
;;; init.el ends here
