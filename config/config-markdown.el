;; -*- lexical-binding: t -*-

(use-package markdown-mode
  :straight t
  ;; GitHub-flavoured: tables, task lists, fenced code
  :mode ("\\.\\(md\\|markdown\\)\\'" . gfm-mode)
  :custom
  (markdown-fontify-code-blocks-natively t)
  (markdown-display-remote-images t)
  (markdown-max-image-size '(800 . 600)))

;; One-shot GitHub-style preview in the browser via go-grip (from Nix), which
;; renders locally (no GitHub API). The server only lives long enough for the
;; browser to load the page, then it's killed; the tab keeps working.
(defun simon/markdown-preview ()
  "Show the current markdown file in the browser, rendered by go-grip."
  (interactive)
  (let ((file (buffer-file-name)))
    (unless file (user-error "Buffer is not visiting a file"))
    (when (file-remote-p file) (user-error "Can't preview remote files"))
    (unless (executable-find "go-grip") (user-error "go-grip is not installed"))
    (when (buffer-modified-p) (save-buffer))
    (let* ((port (let ((probe (make-network-process
                               :name "port-probe" :server t
                               :host "localhost" :service t)))
                   (prog1 (process-contact probe :service)
                     (delete-process probe))))
           (url (format "http://localhost:%d/%s" port
                        (url-hexify-string (file-name-nondirectory file))))
           (default-directory (file-name-directory file))
           (proc (start-process "go-grip" nil "go-grip"
                                "--browser=false" "--no-reload"
                                (format "--port=%d" port)
                                (file-name-nondirectory file)))
           (opened nil))
      ;; Open the browser once go-grip reports the server is up
      (set-process-filter
       proc (lambda (_proc out)
              (when (and (not opened) (string-match-p "Starting server" out))
                (setq opened t)
                (browse-url url)
                (simon/markdown--raise-browser))))
      (run-at-time 10 nil (lambda () (when (process-live-p proc)
                                       (delete-process proc)))))))

(defun simon/markdown--raise-browser ()
  "Raise Chrome; KDE's focus stealing prevention keeps it in the background."
  (when (executable-find "kdotool")
    (run-at-time 0.5 nil
                 (lambda ()
                   (call-process "kdotool" nil 0 nil
                                 "search" "--class" "google-chrome"
                                 "windowactivate")))))

;; "," as markdown local leader (gfm-mode-map inherits markdown-mode-map)
(with-eval-after-load 'evil
  (with-eval-after-load 'markdown-mode
    (evil-define-key 'normal markdown-mode-map
      (kbd ", m") #'simon/markdown-preview
      (kbd ", v") #'simon/markdown-preview)))

(provide 'config-markdown)
