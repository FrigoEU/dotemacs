;; -*- lexical-binding: t -*-

(use-package projectile
  :straight t
  :init
  (projectile-mode)
  :config
  (setq projectile-cache-file (concat dotemacs-cache-directory "projectile.cache"))
  (setq projectile-known-projects-file (concat dotemacs-cache-directory "projectile-bookmarks.eld"))
  (setq projectile-indexing-method 'alien)
  (setq projectile-enable-caching t)
  (setq projectile-files-cache-expire (* 60 60 24 14)) ;; 2 weeks

  (setq projectile-project-search-path '("~/projects/"))

  (add-to-list 'projectile-globally-ignored-directories "elpa")
  (add-to-list 'projectile-globally-ignored-directories ".cache")
  (add-to-list 'projectile-globally-ignored-directories "target")
  (add-to-list 'projectile-globally-ignored-directories "dist")
  (add-to-list 'projectile-globally-ignored-directories "node_modules")
  (add-to-list 'projectile-globally-ignored-directories ".git")
  (add-to-list 'projectile-globally-ignored-directories ".idea")
  (add-to-list 'projectile-globally-ignored-directories ".direnv")

  (projectile-load-known-projects)

  (setq projectile-generic-command
        (concat "rg -0 --hidden --files --color never "
                (mapconcat (lambda (dir) (concat "--glob " "'!" dir "'")) projectile-globally-ignored-directories " ")))


  (defun run-projectile-invalidate-cache (&rest _args)
    ;; We ignore the args to `magit-checkout'.
    (projectile-invalidate-cache nil))
  (advice-add 'magit-checkout
              :after #'run-projectile-invalidate-cache)
  (advice-add 'magit-branch-and-checkout ; This is `b c'.
              :after #'run-projectile-invalidate-cache)

  ;; Projectile's `delete-file' advice calls `projectile-project-p', which on
  ;; a remote `default-directory' runs `abbreviate-file-name' -> TRAMP's
  ;; `file-name-case-insensitive-p'. Until that check is cached, TRAMP probes
  ;; by creating and *deleting* a remote temp file, which re-enters this
  ;; advice -> unbounded recursion over ssh. Hung ghostel's TRAMP terminfo
  ;; push (`simon/ssh-classyprod'). Skip cache upkeep for remote deletes.
  (define-advice delete-file-projectile-remove-from-cache
      (:before-until (filename &rest _) skip-remote)
    (or (file-remote-p filename) (file-remote-p default-directory)))
  )

(provide 'config-projectile)
