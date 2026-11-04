;; -*- lexical-binding: t -*-

(use-package markdown-mode
  :straight t
  ;; GitHub-flavoured: tables, task lists, fenced code
  :mode ("\\.\\(md\\|markdown\\)\\'" . gfm-mode)
  :custom
  (markdown-fontify-code-blocks-natively t)
  (markdown-display-remote-images t)
  (markdown-max-image-size '(800 . 600)))

;; mixed-pitch comes from Nix on Linux (configuration-shared.nix)
(if (eq system-type 'darwin)
    (use-package mixed-pitch :straight t :defer t)
  (use-package mixed-pitch :defer t))

;; Proportional font for prose; only applied when it's installed
(when (find-font (font-spec :family "Inter"))
  (set-face-attribute 'variable-pitch nil :family "Inter" :height 1.1))

(defun simon/markdown-view--setup ()
  "Make the read-only markdown view pretty."
  (setq-local markdown-hide-urls t)
  (setq-local line-spacing 0.2)
  ;; Bigger headings, only in this buffer
  (face-remap-add-relative 'markdown-header-face-1 :height 1.6 :weight 'bold)
  (face-remap-add-relative 'markdown-header-face-2 :height 1.4 :weight 'bold)
  (face-remap-add-relative 'markdown-header-face-3 :height 1.2 :weight 'bold)
  (face-remap-add-relative 'markdown-header-face-4 :height 1.1 :weight 'bold)
  (display-line-numbers-mode -1)
  (visual-line-mode 1)
  (olivetti-mode 1)
  (when (fboundp 'mixed-pitch-mode) (mixed-pitch-mode 1))
  (when (display-graphic-p) (markdown-display-inline-images)))

(add-hook 'markdown-view-mode-hook #'simon/markdown-view--setup)
(add-hook 'gfm-view-mode-hook #'simon/markdown-view--setup)

(defun simon/markdown-view-toggle ()
  "Toggle between editing a markdown buffer and a pretty read-only view."
  (interactive)
  (pcase major-mode
    ('markdown-view-mode (markdown-mode))
    ('gfm-view-mode (gfm-mode))
    ('gfm-mode (gfm-view-mode))
    (_ (markdown-view-mode))))

(with-eval-after-load 'evil
  ;; Motion state: j/k etc. still work, q goes back to editing
  (dolist (mode '(markdown-view-mode gfm-view-mode))
    (evil-set-initial-state mode 'motion))
  (with-eval-after-load 'markdown-mode
    (dolist (map (list markdown-view-mode-map gfm-view-mode-map))
      (evil-define-key 'motion map
        (kbd "q") #'simon/markdown-view-toggle
        (kbd "TAB") #'markdown-cycle
        (kbd "<backtab>") #'markdown-shifttab))))

(provide 'config-markdown)
