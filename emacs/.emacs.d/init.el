;; -*- lexical-binding: t; -*-

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; General
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; emacs
(setq inhibit-startup-message t)  ; don't show the startup message
(setq visible-bell t)  ; flash when the bell rings
(setq use-dialog-box nil)  ; don't use dialog boxes

;; make emacs remember recently opened files
;; (recentf-open-files)
(recentf-mode 1)

;; save minibuffer history (m-x commands, ...)
(savehist-mode 1)

;; remember the last location in a file
(save-place-mode 1)

;; enable mouse
(xterm-mouse-mode 1)

;; reload files when they change on disk
(setq global-auto-revert-non-file-buffers t)
(global-auto-revert-mode 1)

;; highlight current line
(global-hl-line-mode 1)

;; move customization variables to a separate file
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage) ; Load the custom variable file

;; initialize package
;; refresh -> (package-refresh-contents)
(require 'package)
(add-to-list 'package-archives
	     '("gnu" . "https://elpa.gnu.org/packages/"))
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/"))
(package-initialize)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; UI
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(unless (package-installed-p 'gruvbox-theme)
  (package-install 'gruvbox-theme))
(use-package gruvbox-theme
  :config
  (load-theme 'gruvbox t))

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

;; Font configuration
(set-face-attribute 'default nil
                    :family "JetBrainsMono Nerd Font"
                    :height 120  ; 12pt (height is in 1/10pt units)
                    :weight 'light)

;; Set font for new frames
(add-to-list 'default-frame-alist
             '(font . "JetBrainsMono Nerd Font-12:weight=light"))

;; Hangul. Without this the fontset asks only for "something with the ksc5601
;; registry" and macOS picks the family, weight and width on its own, so Korean
;; never matches the Latin face.
;;
;; :weight is left to the face, not pinned in the fontset. A weight pinned in the
;; spec wins over the one the face asks for, so bold Hangul would render at the
;; pinned weight.
;;
;; Unpinned, the light default face needs care. Emacs does not list Apple SD Gothic
;; Neo's weights under their macOS names: Light shows up as ultralight, Thin and
;; UltraLight both as thin, and nothing as light. So the light default face lands on Light (Emacs's
;; ultralight), and a :weight 'light spec finds no match in the family and falls
;; through to whatever else claims the registry (Arial Unicode MS / Noto Sans KR).
;; Hiding the ultralight and thin entries makes the light request settle on regular
;; while bold still reaches bold. face-ignored-fonts is global, so it is added once
;; at load time.
(add-to-list 'face-ignored-fonts "Apple SD Gothic Neo-\\(ultralight\\|thin\\)")

;; The size is deliberately left alone. Scaling Hangul up to exactly two Latin
;; columns aligns org tables but renders Korean at 16px against 12px Latin, which
;; reads as two different type sizes on the same line. Prose wins over table
;; alignment here.
;;
;; run per frame: a daemon has no display when init.el is read, and a fontset set up
;; then does not reach the graphical frames emacsclient creates later.
(defun my/set-hangul-font (&optional frame)
  (with-selected-frame (or frame (selected-frame))
    (set-fontset-font t 'hangul (font-spec :family "Apple SD Gothic Neo"))))

(add-hook 'after-make-frame-functions #'my/set-hangul-font)
(unless (daemonp) (my/set-hangul-font))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; exec-path-from-shell
;; bring my shell environment to emacs
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(unless (package-installed-p 'exec-path-from-shell)
  (package-install 'exec-path-from-shell))

;; initialize environment variables from the shell
(exec-path-from-shell-copy-envs '("PKM_DIR"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Tree-sitter
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(unless (package-installed-p 'tree-sitter)
  (package-install 'tree-sitter))
(unless (package-installed-p 'tree-sitter-langs)
  (package-install 'tree-sitter-langs))

;; enable whenever tree-sitter is supporting the current major mode
;; https://emacs-tree-sitter.github.io/syntax-highlighting/
(global-tree-sitter-mode)
(add-hook 'tree-sitter-after-on-hook #'tree-sitter-hl-mode)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Evil Mode & Extensions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; ensure evil is installed
(unless (package-installed-p 'evil)
  (package-install 'evil))

;; open new window on the right & bottom
(setq evil-vsplit-window-right t)
(setq evil-split-window-below t)

;; fix <TAB> in the org-mode
;; conflict w/ (org-cycle)
(setq evil-want-C-i-jump nil)

;; enable C-u
(setq evil-want-C-u-scroll t)

;; set shiftwidth
(setq evil-shift-width 2)

;; hand the non-editing modes to evil-collection instead of evil's own
;; evil-keybindings.el. must be set before evil loads, which happens at the
;; `require' below since evil-leader pulls it in.
(setq evil-want-keybinding nil)

;; enable evil-leader-mode. must come before `evil-mode' is turned on: evil-leader
;; installs itself via `evil-local-mode-hook', so any buffer that already has evil
;; enabled when this runs never gets the leader map. that left `,' dead in the initial
;; buffers (*scratch*, *Messages*) while working everywhere else.
(unless (package-installed-p 'evil-leader)
  (package-install 'evil-leader))
(require 'evil-leader)
(global-evil-leader-mode)

;; key bindings - leader key
(evil-leader/set-leader ",")
(evil-set-leader 'normal "," t)

;; enable evil-mode
(require 'evil)
(evil-mode 1)

;; vim keys in dired, which stands in for a file explorer: dired plus wdired is the
;; edit-the-directory-as-a-buffer workflow, so it needs the same keys as everything
;; else.
;;
;; The list is not the package's default of every supported mode. It is exactly what
;; evil's own evil-keybindings.el used to cover -- Buffer-menu, dictionary, dired,
;; ert-results, Info, speedbar, ibuffer, ag -- plus wdired, so turning
;; `evil-want-keybinding' off above loses nothing. Loading both is what the package
;; warns about at startup.
(unless (package-installed-p 'evil-collection)
  (package-install 'evil-collection))
(setq evil-collection-mode-list
      '(dired wdired info ibuffer buff-menu ert dictionary speedbar ag))
;; dired shows the full `ls -l' row; permissions, owner, group, size and date are
;; noise when the buffer is being used to move around. `dired-hide-details-mode'
;; leaves the filename column and nothing else, and `(' toggles the rest back on
;; for the rare time it matters.
(add-hook 'dired-mode-hook #'dired-hide-details-mode)

;; give back the two motions vim reserves. dired's own bindings win in normal state
;; otherwise, and `G' is not a harmless mistake there: it runs chgrp on the marked
;; files. chgrp and `gg''s previous meaning stay reachable through M-x.
(with-eval-after-load 'dired
  (evil-define-key 'normal dired-mode-map
    "gg" #'evil-goto-first-line
    "G" #'evil-goto-line))

(require 'evil-collection)
(evil-collection-init)

;; make <RET> follow org-mode links by disabling evil mode's binding (org-return-follow-link)
;; https://emacs.stackexchange.com/questions/46371/how-can-i-get-ret-to-follow-org-mode-links-when-using-evil-mode
(with-eval-after-load 'evil-maps
  ;(define-key evil-motion-state-map (kbd "SPC") nil)
  (define-key evil-normal-state-map (kbd "C-u") 'evil-scroll-up)
  (define-key evil-visual-state-map (kbd "C-u") 'evil-scroll-up)
  (define-key evil-motion-state-map (kbd "C-u") 'evil-scroll-up)
  (define-key evil-motion-state-map (kbd "TAB") nil)
  (define-key evil-motion-state-map (kbd "RET") nil))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Org Mode
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; force .org -> org-mode to the FRONT of auto-mode-alist. on case-insensitive fs
;; (macOS) dockerfile-ts-mode-maybe otherwise wins for names like "...dockerfile.org",
;; breaking org-refile's target scan ("must be org-mode"). add-to-list won't reorder an
;; existing entry, so delete then prepend.
(setq auto-mode-alist
      (cons '("\\.org\\'" . org-mode)
            (assoc-delete-all "\\.org\\'" auto-mode-alist)))

(defun dw/org-mode-setup ()
  (org-indent-mode)
  (auto-fill-mode 0) ; disable hard wrapping
  (visual-line-mode 1) ; enable soft wrapping
  (setq evil-auto-indent nil))

(use-package org
  :hook (org-mode . dw/org-mode-setup)
  :config
  ;; restore classic easy templates (<s TAB, <e TAB, ...); removed from org core in 9.2
  (require 'org-tempo)
  (setq org-ellipsis " ▾"
	org-hide-emphasis-markers t))

;; org-mode inline code style (gruvbox)
(custom-set-faces
 '(org-verbatim ((t (:foreground "#8ec07c" :background "#3c3836"))))  ; aqua
 '(org-code ((t (:foreground "#fe8019" :background "#3c3836")))))

;; my org-files directory: the roam notes. resolve symlinks so roam and refile agree
;; on paths.
(setq org-directory
  (file-truename
   (concat (or (getenv "PKM_DIR") (expand-file-name "~/pkm")) "/org")))

(setq org-todo-keywords
  '((sequence "TODO(t)" "WAIT(w)" "|" "DONE(d)" "KILL(k)")))

;; org-capture: evil :q/:wq finalizes capture buffer
(with-eval-after-load 'org-capture
  (evil-define-key nil org-capture-mode-map
    [remap evil-save-and-close] #'org-capture-finalize
    [remap evil-save-modified-and-close] #'org-capture-finalize
    [remap evil-quit] #'org-capture-finalize))

;; make <RET> follow links
(setq org-return-follows-link t)

;; setup #+STARTUP globally
(setq org-startup-folded 'content)

;; auto-update checkbox statistics cookies
(defun my/org-auto-update-checkbox-cookies ()
  "Add [/] cookies to headings and to list items that own checkboxes.
Headings without checkboxes have their cookie removed."
  (interactive)
  ;; normalize lowercase [x] -> [X]; org only tallies uppercase, so a hand-typed
  ;; [x] would otherwise count as unchecked and skew the [/] cookie.
  (save-excursion
    (goto-char (point-min))
    (while (re-search-forward "^[ \t]*- \\[\\(x\\)\\]" nil t)
      (replace-match "X" nil nil nil 1)))
  (save-excursion
    (goto-char (point-min))
    (while (re-search-forward org-heading-regexp nil t)
      (let* ((heading-start (line-beginning-position))
             (heading-end (line-end-position))
             (has-checkboxes nil)
             (has-cookie nil))
        ;; Check if heading already has a statistics cookie
        (save-excursion
          (goto-char heading-start)
          (setq has-cookie (re-search-forward "\\[\\([0-9]*%\\|[0-9]*/[0-9]*\\)\\]" heading-end t)))
        ;; Check if heading's direct content has checkboxes (excluding subheadings)
        (save-excursion
          (org-back-to-heading t)
          (let ((content-end (save-excursion
                               (outline-next-heading)
                               (point))))
            (setq has-checkboxes (re-search-forward "^[ \t]*- \\[[ X-]\\]" content-end t))))
        ;; Add or remove cookie
        (cond
         ((and has-checkboxes (not has-cookie))
          ;; Add [/] at the end of heading
          (goto-char heading-end)
          (insert " [/]"))
         ((and (not has-checkboxes) has-cookie)
          ;; Remove the cookie
          (goto-char heading-start)
          (when (re-search-forward "\\[\\([0-9]*%\\|[0-9]*/[0-9]*\\)\\]" heading-end t)
            (replace-match "")))))))
  ;; Sync [/] on checkbox list items that own nested checkbox children: add when
  ;; children appear, remove when they're gone (heading pass above only cookies
  ;; headings). Walk items bottom-up so an edit never shifts a not-yet-visited
  ;; item's position; wrap each edit in save-excursion so point stays put.
  (save-excursion
    (goto-char (point-max))
    (while (re-search-backward "^[ \t]*- \\[[ X-]\\]" nil t)
      (let* ((item-indent (current-indentation))
             (item-eol (line-end-position))
             (cookie-re " ?\\(\\[[0-9]*/[0-9]*\\]\\|\\[[0-9]*%\\]\\)")
             (has-cookie (save-excursion
                           (re-search-forward cookie-re item-eol t)))
             (has-child (save-excursion
                          (forward-line 1)
                          (catch 'found
                            (while (not (eobp))
                              (cond
                               ((looking-at-p "^[ \t]*$") (forward-line 1))          ; blank: keep scanning
                               ((<= (current-indentation) item-indent) (throw 'found nil)) ; sibling/dedent
                               ((looking-at-p "^[ \t]*- \\[[ X-]\\]") (throw 'found t))    ; deeper checkbox
                               (t (forward-line 1))))))))
        (cond
         ((and has-child (not has-cookie))
          (save-excursion (goto-char item-eol) (insert " [/]")))
         ((and (not has-child) has-cookie)
          (save-excursion
            (goto-char (line-beginning-position))
            (when (re-search-forward cookie-re item-eol t)
              (replace-match ""))))))))
  ;; Update all statistics cookies
  (org-update-checkbox-count 'all))

;; auto-update checkbox heading on save
(add-hook 'org-mode-hook
          (lambda ()
            (add-hook 'before-save-hook 'my/org-auto-update-checkbox-cookies nil 'local)))

(use-package evil-org
  :ensure t
  :after org
  :hook (org-mode . (lambda () evil-org-mode)))

(defun markdown-to-org-link-paste ()
  "Convert markdown link in clipboard to org link format and paste it."
  (interactive)
  (let* ((clipboard (current-kill 0))
         (markdown-regex "\\[\\(.*?\\)\\](\\(.*?\\))")
         text url org-link)
    (if (string-match markdown-regex clipboard)
        (progn
          (setq text (match-string 1 clipboard)
                url (match-string 2 clipboard)
                org-link (format "[[%s][%s]]" url text))
          (insert org-link))
      (message "No markdown link found at clipboard"))))

(defun my/create-heading-node ()
  "현재 헤딩에 ID를 만들고 org-roam-db를 업데이트"
  (interactive)
  (org-id-get-create)
  (org-roam-db-update-file))

;; C-c p to paste markdown link as org link
(global-set-key (kbd "C-c p") 'markdown-to-org-link-paste)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; org-bullets
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; ensure org-bullets is installed
(unless (package-installed-p 'org-bullets)
  (package-install 'org-bullets))

(use-package org-bullets
  :config
  (add-hook 'org-mode-hook (lambda () (org-bullets-mode 1))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; org-download
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(unless (package-installed-p 'org-download)
  (package-install 'org-download))
(require 'org-download)

;; every download, drop and paste lands flat in data/ next to the note, behind a
;; relative file: link. the paths stay relative to the buffer: an absolute directory
;; turns links absolute when the note is opened through a symlinked path.
;; org-download's directory variables are buffer-local, so set their defaults.
(setq-default org-download-method 'directory
              org-download-image-dir "data"
              org-download-heading-lvl nil)
;; microseconds in the name prefix, so the same file dropped twice never collides.
(setq-default org-download-timestamp "%Y-%m-%d_%H-%M-%S-%6N_")

;; clipboard image paste (yank-media): saved as data/clipboard-<timestamp>.png. the
;; default name ends in ".%6N", which the extension swap eats, so two pastes in the
;; same second overwrite each other; join the microseconds with "-" instead.
(setq org-yank-image-save-method "data/"
      org-yank-image-file-name-function
      (lambda () (format-time-string "clipboard-%Y%m%dT%H%M%S-%6N")))

;; drops: org installs its own buffer-local handler for local files ahead of
;; org-download's. it keeps the original file name, so dropping a second image.png
;; fails with file-already-exists, and non-images go to org-attach's data/<id>/.
;; removing it hands every drop to org-download, which prefixes a timestamp.
(add-hook 'org-mode-hook
          (lambda ()
            (setq-local dnd-protocol-alist
                        (seq-remove (lambda (e) (eq (cdr e) 'org--dnd-multi-local-file-handler))
                                    dnd-protocol-alist))))

;; toggle every image preview in the buffer. decides from the overlays actually
;; shown, since org-download and #+STARTUP also turn previews on.
(defun my/org-toggle-images ()
  "Show every image preview in the buffer, or hide them all."
  (interactive)
  (org-link-preview
   (if (seq-some (lambda (o) (overlay-get o 'org-image-overlay))
                 (overlays-in (point-min) (point-max)))
       '(64)
     '(16))))

;; open the link at point in the system app (Preview for images).
(defun my/org-open-external ()
  "Open the link at point in the application the system uses for it."
  (interactive)
  (org-open-at-point '(16)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Org Roam
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; ensure org-roam is installed
(unless (package-installed-p 'org-roam)
  (package-install 'org-roam))

;; tell note directory to org-roam
(setq org-roam-directory org-directory)

;; run (org-roam-db-sync) automatically
(org-roam-db-autosync-mode)

;; org-capture templates — dump to flat inbox.org, triage later via refile (,c i)
(setq org-capture-templates
      `(("i" "Inbox" entry
         (file ,(expand-file-name "inbox.org" org-roam-directory))
         "* %?"
         :empty-lines 1)))

;; org-refile — empty inbox.org into any roam note (C-c C-w)
(defun my/org-roam-refile-targets ()
  "Org files under `org-roam-directory', excluding dotfiles/dotdirs."
  (seq-remove (lambda (f) (string-match-p "/\\." f))
              (directory-files-recursively org-roam-directory "\\.org$")))

(setq org-refile-targets '((my/org-roam-refile-targets :maxlevel . 3))
      org-refile-use-outline-path 'file       ; show file path in completion
      org-outline-path-complete-in-steps nil  ; one-shot completion (vertico-friendly)
      org-refile-allow-creating-parent-nodes 'confirm)

;; drain Apple Notes "Inbox" (mobile staging inbox) into inbox.org, then refresh it.
;; script path derived from the init.el symlink -> no hardcoded dotfiles path.
(defconst my/dotfiles-dir
  (expand-file-name "../../" (file-name-directory
                              (file-truename (or load-file-name user-init-file))))
  "Dotfiles repo root, resolved via the init.el symlink.")

(defun my/org-drain-apple-notes ()
  "Drain the Apple Notes staging inbox into inbox.org and refresh its buffer."
  (interactive)
  (let ((out (shell-command-to-string
              (shell-quote-argument
               (expand-file-name "scripts/drain-apple-notes.sh" my/dotfiles-dir))))
        (buf (get-file-buffer (expand-file-name "inbox.org" org-roam-directory))))
    (when buf (with-current-buffer buf (revert-buffer t t t)))
    (message "%s" (string-trim out))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; org-roam-ui
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(unless (package-installed-p 'org-roam-ui)
  (package-install 'org-roam-ui))
(use-package org-roam-ui
    :after org-roam
    :init
    (setq httpd-host "127.0.0.1")
    :config
    (setq org-roam-ui-sync-theme t
          org-roam-ui-follow t
          org-roam-ui-update-on-save t
          org-roam-ui-open-on-start nil)
    (org-roam-ui-mode 1))

;; consult-org-roam.el
(unless (package-installed-p 'consult-org-roam)
  (package-install 'consult-org-roam))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; consult
;; adds search and navigation commands
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(setq consult-fd-args "fd --hidden")
(setq consult-async-min-input 0)

;; ensure marginalia is installed
(unless (package-installed-p 'marginalia)
  (package-install 'marginalia))

;; Enable rich annotations using the Marginalia package
(use-package marginalia
  ;; Bind `marginalia-cycle' locally in the minibuffer.  To make the binding
  ;; available in the *Completions* buffer, add it to the
  ;; `completion-list-mode-map'.
  :bind (:map minibuffer-local-map
         ("M-A" . marginalia-cycle))

  ;; The :init section is always executed.
  :init

  ;; Marginalia must be activated in the :init section of use-package such that
  ;; the mode gets enabled right away. Note that this forces loading the
  ;; package.
  (marginalia-mode))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; vertico
;; vertical completion
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; ensure vertico is installed
(unless (package-installed-p 'vertico)
  (package-install 'vertico))
(unless (package-installed-p 'orderless)
  (package-install 'orderless))

;; Enable vertico
(use-package vertico
  :custom
  (vertico-scroll-margin 0) ;; Different scroll margin
  (vertico-count 30) ;; Show more candidates
  (vertico-resize t) ;; Grow and shrink the Vertico minibuffer
  (vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  :init
  (vertico-mode))

;; Persist history over Emacs restarts. Vertico sorts by history position.
(use-package savehist
  :init
  (savehist-mode))

;; A few more useful configurations...
(use-package emacs
  :custom
  ;; Support opening new minibuffers from inside existing minibuffers.
  (enable-recursive-minibuffers t)
  ;; Hide commands in M-x which do not work in the current mode.  Vertico
  ;; commands are hidden in normal buffers. This setting is useful beyond
  ;; Vertico.
  (read-extended-command-predicate #'command-completion-default-include-p)
  :init
  ;; Add prompt indicator to `completing-read-multiple'.
  ;; We display [CRM<separator>], e.g., [CRM,] if the separator is a comma.
  (defun crm-indicator (args)
    (cons (format "[CRM%s] %s"
                  (replace-regexp-in-string
                   "\\`\\[.*?]\\*\\|\\[.*?]\\*\\'" ""
                   crm-separator)
                  (car args))
          (cdr args)))
  (advice-add #'completing-read-multiple :filter-args #'crm-indicator)

  ;; Do not allow the cursor in the minibuffer prompt
  (setq minibuffer-prompt-properties
        '(read-only t cursor-intangible t face minibuffer-prompt))
  (add-hook 'minibuffer-setup-hook #'cursor-intangible-mode))

;; Optionally use the `orderless' completion style.
(use-package orderless
  :custom

  ;; Configure a custom style dispatcher (see the Consult wiki)
  ;; (orderless-style-dispatchers '(+orderless-consult-dispatch orderless-affix-dispatch))
  ;; (orderless-component-separator #'orderless-escapable-split-on-space)
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Key Bindings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; org-mode
(evil-leader/set-key "on" 'org-toggle-narrow-to-subtree)
(evil-leader/set-key "oi" 'my/org-toggle-images)
(evil-leader/set-key "oo" 'my/org-open-external)

;; org-capture
(evil-leader/set-key "c" 'org-capture)

;; drain Apple Notes staging inbox -> inbox.org
(evil-leader/set-key "nd" 'my/org-drain-apple-notes)

;; consult
(evil-leader/set-key "ff" 'consult-fd)
(evil-leader/set-key "fr" 'consult-ripgrep)
(evil-leader/set-key "fb" 'consult-buffer)

;; org-roam
(evil-leader/set-key "zf" 'consult-org-roam-file-find)
(evil-leader/set-key "zz" 'org-roam-capture)
(evil-leader/set-key "zr" 'consult-org-roam-search)
(evil-leader/set-key "zb" 'consult-org-roam-backlinks)
(evil-leader/set-key "zi" 'org-roam-node-insert)
(evil-leader/set-key "ze" 'org-roam-extract-subtree) ; inbox 항목 → 새 zettel
(evil-leader/set-key "zR" 'org-roam-refile)          ; subtree → 기존 노드(제목 선택)

;; tabs
(tab-bar-mode 1)
(evil-leader/set-key "tn" 'tab-new)
(evil-leader/set-key "tc" 'tab-close)
(evil-leader/set-key "to" 'tab-close-other)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Misc 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; load local config file
(let ((local-file (expand-file-name "local.el" user-emacs-directory)))
  (when (file-exists-p local-file)
    (message "Loading local.el from: %s" local-file)
    (load local-file)))
