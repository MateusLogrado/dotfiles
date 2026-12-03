;;; -*- lexical-binding: t; -*-

;; Configuração básica do Emacs

(setq inhibit-startup-message t) ; Tira o menu default do Emacs

(global-display-line-numbers-mode t) ; Exibe numeração de linhas
(column-number-mode t) ; Exibe coluna atual na modeline
(global-hl-line-mode -1) ; Exibe destaque de linha
(electric-pair-mode 1)

(global-unset-key (kbd "C-z")) ; Inibe Crtl-Z (suspend frame)
(delete-selection-mode t) ; O texto substitui a seleção

;; Rolagem mais suave
(setq mouse-wheel-scroll-amount '(2 ((shift) . 1))
      mouse-wheel-progressive-speed nil
      mouse-wheel-follow-mouse 't
      scroll-step 1)


;; Quebras de linha
(global-visual-line-mode t)

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t )
(package-initialize)

(unless (package-installed-p 'gruvbox-theme)
  (package-refresh-contents)
  (package-install 'gruvbox-theme))

(load-theme 'gruvbox-dark-medium t)

(defun meu/aplicar-fundo-transparente (&optional frame)
  (with-selected-frame (or frame (selected-frame))
    (unless (display-graphic-p)
      (set-face-background 'default "unspecified-bg" frame))))

(add-hook 'after-make-frame-functions #'meu/aplicar-fundo-transparente)
(meu/aplicar-fundo-transparente)

(use-package treesit-auto
  :ensure t
  :custom
  (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

(let ((npm-bin (expand-file-name "~/.npm-global/bin")))
  (setenv "PATH" (concat npm-bin ":" (getenv "PATH")))
  (add-to-list 'exec-path npm-bin))

(setq lsp-clients-typescript-init-opts
      `(:tsserver
        (:path ,(expand-file-name
                 "~/.npm-global/lib/node_modules/typescript/lib/tsserver.js"))))

(setq lsp-clients-angular-language-server-command
      (let ((root (expand-file-name "~/.npm-global/lib/node_modules")))
        `("ngserver" "--stdio"
          "--tsProbeLocations" ,root
          "--ngProbeLocations" ,root)))

(use-package lsp-mode
  :ensure t
  :init
  ;; Tecla de prefixo para comandos do LSP
  (setq lsp-keymap-prefix "C-c l")
  :hook (;; Web (HTML / CSS / JS / TS / React)
	(html-mode . lsp-deferred)
         (css-mode . lsp-deferred)
         (js-mode . lsp-deferred)
         (typescript-mode . lsp-deferred)
         (tsx-ts-mode . lsp-deferred)
         (typescript-ts-mode . lsp-deferred)
         ;; C / C++
         (c-mode . lsp-deferred)
         (c++-mode . lsp-deferred)
         (c-ts-mode . lsp-deferred)
         ;; Integração com which-key (mostra atalhos disponíveis)
         (lsp-mode . lsp-enable-which-key-integration))
  :commands (lsp lsp-deferred))

(use-package treemacs
  :ensure t
  :defer t
  :bind ("<f8>" . treemacs)
  :config
  (setq treemacs-no-png-images t)
  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t))

(use-package lsp-treemacs
  :ensure t
  :after (lsp-mode treemacs)
  :config
  (lsp-treemacs-sync-mode 1))

(use-package yasnippet
  :ensure t
  :config
  (yas-global-mode 1))

(use-package yasnippet-snippets
  :ensure t
  :after yasnippet)

(use-package company
  :ensure t
  :hook (after-init . global-company-mode)
  :custom
  (company-idle-delay 0.1)           ;; Tempo (em segundos) para o menu abrir
  (company-minimum-prefix-length 1)) ;; Abre após digitar 1 letra

(use-package flycheck
  :ensure t
  :init (global-flycheck-mode))

(use-package lsp-ui
  :ensure t
  :hook (lsp-mode . lsp-ui-mode)
  :commands lsp-ui-mode
  :custom
  ;; Mostra documentação e tipos ao parar o cursor
  (lsp-ui-doc-enable t)
  (lsp-ui-doc-position 'at-point) ;; Exibe perto do cursor (ou 'top para topo da janela)
  (lsp-ui-doc-delay 0.3)          ;; Tempo parado antes de abrir a caixa
  ;; Mostra a mensagem de erro diretamente no final da linha (opcional)
  (lsp-ui-sideline-enable t)
  (lsp-ui-sideline-show-diagnostics t))
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(company flycheck gruvbox-theme lsp-ui yasnippet yasnippet-snippets)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(put 'upcase-region 'disabled nil)
