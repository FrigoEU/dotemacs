
(with-eval-after-load 'tramp
  ;; Use the Mac's login-shell PATH (Homebrew, ~/.local/bin, etc.)
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path)

  ;; Needed for agent-shell (from its README); also makes eglot faster
  (connection-local-set-profile-variables
   'remote-direct-async-process '((tramp-direct-async-process . t)))

  (connection-local-set-profiles
   '(:application tramp :machine "nobi-mac") 'remote-direct-async-process)

  (add-to-list 'tramp-connection-properties
               (list (regexp-quote "/ssh:nobi-mac:") "direct-async" t))

  ;; Tramp to nobi-mac complained about a command being too long, not structural issue -> just make it larger
  (add-to-list 'tramp-connection-properties
               (list (regexp-quote "/ssh:nobi-mac:") "pipe-buf" 65536))
  )

