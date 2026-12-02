;; -*- lexical-binding: t -*-

;; Roc: roc-ts-mode (tree-sitter), eglot via `roc experimental-lsp', apheleia
;; via `roc fmt --stdin'. The `roc' binary comes from the project's flake (envrc).
;; Grammar: M-x roc-ts-install-treesit-grammar (once).

(use-package roc-ts-mode
  :straight t
  :mode "\\.roc\\'"
  :config
  ;; roc-ts-mode's numbers query targets an older tree-sitter-roc; the current
  ;; grammar (modern syntax) dropped uint/iint/decimal/natural, which makes the
  ;; whole query fail ("Node type error"). Swap in the current node types.
  (let ((rules (memq :feature roc-ts--ts-font-lock-rules)))
    (while rules
      (when (eq (cadr rules) 'numbers)
        (setcar (cddr rules)
                '((int) @font-lock-number-face
                  (xint) @font-lock-number-face
                  (float) @font-lock-number-face
                  (negative_number) @font-lock-number-face
                  (number_with_suffix) @font-lock-number-face)))
      (setq rules (memq :feature (cddr rules)))))

  (add-hook 'roc-ts-mode-hook #'eglot-ensure)

  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs
                 '(roc-ts-mode . ("roc" "experimental-lsp"))))

  (with-eval-after-load 'apheleia
    (setf (alist-get 'roc-fmt apheleia-formatters)
          '("roc" "fmt" "--stdin"))
    (add-to-list 'apheleia-mode-alist '(roc-ts-mode . roc-fmt))))
