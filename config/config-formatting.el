;; -*- lexical-binding: t -*-

;; Formatting
(when (not (eq system-type 'windows-nt))
  (use-package apheleia
    :straight t
    :init
    (apheleia-global-mode +1)
    :config
    ;; Run formatters on the TRAMP host (e.g. nobi-mac), where the project's
    ;; toolchain lives. Default `cancel' refuses to format remote buffers.
    (setq apheleia-remote-algorithm 'remote)

    (setf (alist-get 'rustfmt apheleia-formatters)
          '("rustfmt" "--quiet" "--emit" "stdout" "--edition" "2024")
          )

    (setf (alist-get 'ktfmt apheleia-formatters)
          '("ktfmt" "--do-not-remove-unused-imports" "-"))

    (add-to-list 'apheleia-mode-alist '(kotlin-ts-mode . ktfmt))
    ;; (add-to-list 'apheleia-mode-alist '(kotlin-ts-mode . ktlint))

    (add-to-list 'apheleia-mode-alist '(swift-ts-mode . swift-format))
    ;; Format the buffer via stdin; `filepath' (unlike `buffer-file-name') is
    ;; made remote-local by apheleia, and lets swift-format find .swift-format.
    ;; In TRAMP buffers, run it through a plain local `ssh HOST' instead of
    ;; apheleia's `remote' algorithm: that one is synchronous and does several
    ;; TRAMP round trips (2-3s freeze), while ssh reuses the ControlMaster
    ;; connection and runs async. `xcrun' avoids depending on the remote PATH.
    (defun simon/apheleia-remote-prefix ()
      ;; Under the `remote' algorithm the command already runs on HOST.
      (when-let ((host (and (not (eq apheleia-remote-algorithm 'remote))
                            (file-remote-p default-directory 'host))))
        (list "ssh" host "xcrun")))
    (setf (alist-get 'swift-format apheleia-formatters)
          '((simon/apheleia-remote-prefix)
            "swift-format" "format" "--assume-filename" filepath "-"))
    (add-hook 'swift-ts-mode-hook
              (lambda ()
                (when (file-remote-p default-directory)
                  (setq-local apheleia-remote-algorithm 'local))))

    ;; Use oxfmt instead of prettier for JS/TS when available in PATH
    (setf (alist-get 'oxfmt apheleia-formatters)
          '("oxfmt" "--stdin-filepath" filepath))

    (defun my/apheleia-use-oxfmt-maybe ()
      "Set `apheleia-formatter' to oxfmt if available, else leave default."
      (when (executable-find "oxfmt")
        (setq-local apheleia-formatter 'oxfmt)))

    (dolist (hook '(js-mode-hook js-ts-mode-hook
                                 typescript-mode-hook typescript-ts-mode-hook
                                 tsx-ts-mode-hook))
      (add-hook hook #'my/apheleia-use-oxfmt-maybe))

    ;; Re-check after envrc updates the buffer environment, since
    ;; envrc-mode activates after major-mode hooks have already run.
    (advice-add 'envrc--apply :after
                (lambda (buf &rest _)
                  (with-current-buffer buf
                    (when (apply #'derived-mode-p
                                 '(js-mode js-ts-mode
                                           typescript-mode typescript-ts-mode
                                           tsx-ts-mode))
                      (my/apheleia-use-oxfmt-maybe)))))

    ;; (add-to-list 'apheleia-formatters
    ;;              '(prettier-sql "apheleia-npx" "prettier" "--stdin-filepath" filepath
    ;;                             (apheleia-formatters-js-indent "--use-tabs" "--tab-width"))
    ;;              )
    ;; (add-to-list 'apheleia-mode-alist '(sql-mode . prettier-sql))
    )
  )


;; Not necessary on linux as there apheleia works...
(when (eq system-type 'windows-nt)
  (use-package prettier-js
    :straight t
    :config
    (add-hook 'js-mode-hook 'prettier-js-mode)
    (add-hook 'web-mode-hook 'prettier-js-mode)
    )
  )

(setq css-indent-offset 2)
