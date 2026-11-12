;; -*- lexical-binding: t -*-

(use-package markdown-mode
  :straight t
  ;; GitHub-flavoured: tables, task lists, fenced code
  :mode ("\\.\\(md\\|markdown\\)\\'" . gfm-mode)
  :custom
  (markdown-fontify-code-blocks-natively t)
  (markdown-display-remote-images t)
  (markdown-max-image-size '(800 . 600)))

;; Live GitHub-style preview in the browser. Pinned to go-grip, which renders
;; locally; the `grip' backend would upload the buffer to GitHub's API.
;; The go-grip binary comes from Nix on Linux (configuration-shared.nix)
(use-package grip-mode
  :straight t
  :defer t
  :custom
  (grip-command 'go-grip)
  (grip-preview-in-webkit nil)
  :config
  ;; KDE's focus stealing prevention keeps Chrome in the background when Emacs
  ;; opens a tab, so raise it explicitly (kdotool comes from Nix).
  (defun simon/grip--raise-browser (&rest _)
    (when (executable-find "kdotool")
      (run-at-time 0.5 nil
                   (lambda ()
                     (call-process "kdotool" nil 0 nil
                                   "search" "--class" "google-chrome"
                                   "windowactivate")))))
  (advice-add 'grip--browse-url :after #'simon/grip--raise-browser))

;; "," as markdown local leader (gfm-mode-map inherits markdown-mode-map)
(with-eval-after-load 'evil
  (with-eval-after-load 'markdown-mode
    (evil-define-key 'normal markdown-mode-map
      (kbd ", m") #'grip-mode
      (kbd ", v") #'grip-mode)))

(provide 'config-markdown)
