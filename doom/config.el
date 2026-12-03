(after! time
  ;; (setq display-time-string-forms
        ;; '((propertize (concat 24-hr time) 'face 'doom-modeline-time)))
  (setq display-time-format "%H:%M")
  (setq display-time-default-load-average nil))
  (setq display-time-interval 60)
  (display-time-mode 1)


;; >>> ArchGodot/OpenCode: MOVED (font size now lives in "OS Specific Configs")
;; The only setting that differs between the Mac mini and the Pi. Moved out of
;; this section so every per-OS decision has exactly one home. See below.
;; <<< ArchGodot/OpenCode: END

;; History of this setting, kept for reference -- the live value is chosen per-OS
;; in the "OS Specific Configs" section below (doom-one on the Pi, old-hope on the
;; Mac). Do NOT uncomment one of these: a second unconditional setq is exactly
;; how the two machines drift apart again.
;; (setq doom-theme 'doom-one)
(setq doom-font (font-spec :family "JetBrains Mono" :size 18))
(setq doom-theme 'doom-moonlight)

;; Set background opacity for current and future frames (0 = invisible, 100 = opaque)
(set-frame-parameter nil 'alpha-background 65)
(add-to-list 'default-frame-alist '(alpha-background . 85))

;; (setq doom-theme 'wombat)
;; (setq doom-theme 'doom-1337)
;; (setq doom-theme 'doom-old-hope)

(setq display-line-numbers-type t)

(cond
 ((eq system-type 'linux-nt)
  (setq doom-font (font-spec :family "JetBrains Mono" :size 18))
  (setq doom-theme 'doom-moonlight))

 ((eq system-type 'darwin)
  (setq doom-font (font-spec :family "JetBrains Mono" :size 18))
  (setq doom-theme 'doom-shades-of-purple)))
  ;; (setq doom-theme 'doom-old-hope)))

(setq org-directory "~/org/")
(setq org-modern-table-vertical 1)
(setq org-modern-table t)
(add-hook 'org-mode-hook #'hl-todo-mode)

(custom-set-faces!
  '(org-level-8 :inherit outline-3 :height 1.0)
  '(org-level-7 :inherit outline-3 :height 1.0)
  '(org-level-6 :inherit outline-3 :height 1.1)
  '(org-level-5 :inherit outline-3 :height 1.2)
  '(org-level-4 :inherit outline-3 :height 1.3)
  '(org-level-3 :inherit outline-3 :height 1.4)
  '(org-level-2 :inherit outline-2 :height 1.5)
  '(org-level-1 :inherit outline-1 :height 1.6)
  '(org-document-title :height 1.8 :bold t :underline nil))

;; >>> ArchGodot/OpenCode: ADDED (org emphasis color) -- search "OpenCode" to remove
;; Org puts *bold* and /italic/ emphasis on the plain `bold' and `italic' faces.
;; doom-old-hope renders those as bright white, which is nearly unreadable next
;; to normal text. Goal: emphasis reads like markdown's orange, while the
;; markers themselves stay hidden -- so only the text between the *s is colored.
;;
;; The color is the theme's own `orange' palette entry (#ee7b29, from
;; doom-old-hope-theme.el), hardcoded so this block has NO dependency on any
;; other mode being loaded.
;;
;; HISTORY, and why the obvious approach failed twice:
;;   1. First attempt inherited `font-lock-emphasis-face'. That face does not
;;      exist in Emacs, and :inherit of a missing face is NOT an error -- Emacs
;;      silently inherits nothing, so the text stayed white and looked like the
;;      config "worked".
;;   2. Second attempt inherited `markdown-bold-face' / `markdown-italic-face'
;;      to track markdown exactly. But that makes org depend on markdown-mode
;;      being installed, and it is not installed on the pi -- so org emphasis
;;      silently went white again, in a different machine, same symptom.
;;   Lesson: never :inherit a face you have not confirmed exists with (facep).
;;   A literal color cannot fail this way.
;;
;; Deliberately NOT changed: =verbatim=, ~code~, +strike+ and _underline_ are all
;; as they were. Nothing else in org is affected.
;;
;; To revert: delete everything between these two marker lines.
;; If you switch themes and want the new theme's orange, re-read its `orange'
;; entry:  grep -n "'(orange" <theme>.el
;; Attribute values are deliberately UNQUOTED. In a defface spec a bare symbol
;; is the literal attribute value, while a quoted one (:weight 'bold) is an
;; error: "Wrong type argument: symbolp, 'bold". Verified against Emacs 30.1.
(defface org-emphasis-bold
  '((t :foreground "#ee7b29" :weight bold))
  "Org *bold* emphasis, in the theme's orange.")
(defface org-emphasis-italic
  '((t :foreground "#ee7b29" :slant italic))
  "Org /italic/ emphasis, in the theme's orange.")
;; Markers hidden, so only the emphasized text carries the color. This is also
;; org's own default from 9.x, but set it explicitly so the behavior does not
;; depend on the org version.
(setq org-hide-emphasis-markers t)
(setq org-emphasis-alist
      '(("*" org-emphasis-bold)
        ("/" org-emphasis-italic)
        ("_" underline)
        ("=" org-verbatim verbatim)
        ("~" org-code verbatim)
        ("+" (:strike-through t))))
;; <<< ArchGodot/OpenCode: END

;; >>> ArchGodot/OpenCode: ADDED (terminal-only) -- search "OpenCode" to remove
;; THE ACTUAL CAUSE (found in doom-old-hope-theme.el):
;;   line 106:  (-modeline-pad (when doom-old-hope-padded-modeline
;;                             (if (integerp doom-old-hope-padded-modeline)
;;                                 doom-old-hope-padded-modeline 4)))
;;   line 133:  (mode-line ... :box (if -modeline-pad
;;                                 `(:line-width ,-modeline-pad :color ,modeline-bg)))
;; So the "blue line" is not a border around the frame -- it is a FOUR-CELL-WIDE
;; :box that doom-old-hope draws on the mode line whenever its
;; `doom-old-hope-padded-modeline' defcustom is non-nil. A :line-width 4 box is
;; fine on a GUI frame, but a terminal draws it as a solid 4-row blue bar across
;; the top and bottom of every frame. That is the "blue line from nowhere", and
;; it is why wombat looked clean by comparison.
;;
;; FIX: turn the padding off. That is the theme's own supported knob, and
;; because `-modeline-pad' is computed at theme-definition time, it must be set
;; BEFORE the theme is applied -- so it is set here and again in the
;; `after-load-theme' hook below, which is order-independent.
;;
;; A terminal check is used so the Mac mini's GUI frames keep the padding.
;; `:box nil' is then swept over the three other faces that also get the box
;; (mode-line-inactive, and both solaire faces), which the defcustom path alone
;; would leave behind.
;;
;; API traps hit while writing this, both fixed and recorded:
;;   1. There is NO `custom-set-faces!' -- that bang variant does not exist in
;;      Emacs 30.1. The function is `custom-set-faces' (cus-face.el).
;;   2. Its arguments must be (FACE SPEC) where SPEC is a full conditional spec
;;      -- ((t (...))) -- NOT a bare plist. A bare plist such as
;;      '(mode-line :inherit default :box nil) throws
;;      "Wrong type argument: listp, :inherit". Shape copied from the working
;;      MarkDown Config block below.
;;
;; To revert: delete everything between these two marker lines.
(defun my--tty-kill-modeline-pad ()
  "Remove doom-old-hope's 4-row mode-line box in a terminal. See TTY Fixes."
  (when (and (not (display-graphic-p))
             (boundp 'doom-old-hope-padded-modeline))
    (setq doom-old-hope-padded-modeline nil)
    (custom-set-faces
     '(mode-line ((t (:box nil :overline nil :underline nil))))
     '(mode-line-inactive ((t (:box nil :overline nil :underline nil))))
     '(header-line ((t (:box nil :overline nil :underline nil))))
     '(solaire-mode-line-face ((t (:box nil))))
     '(solaire-mode-line-inactive-face ((t (:box nil)))))))

(my--tty-kill-modeline-pad)
;; Re-apply if the theme loads later, so this does not depend on load order.
(add-hook 'after-load-theme #'my--tty-kill-modeline-pad)
;; <<< ArchGodot/OpenCode: END

(setq markdown-header-scaling t)

(custom-set-faces
 '(markdown-header-face-1 ((t (:inherit markdown-header-face :height 1.6))))
 '(markdown-header-face-2 ((t (:inherit markdown-header-face :height 1.4))))
 '(markdown-header-face-3 ((t (:inherit markdown-header-face :height 1.2))))
 '(markdown-header-face-4 ((t (:inherit markdown-header-face :height 1.1))))
 )

(map! :leader
      :desc "Comment Line" "#" #'comment-line)
(map! :leader
      :desc "Toggle SmartParens" "t s" #'smartparens-mode)
(map! :leader
      :desc "Centaur-Tabs BackWard" "t p" #'centaur-tabs-backward)
(map! :leader
      :desc "Centaur-Tabs ForWard" "t n" #'centaur-tabs-forward)
(map! :leader
      :desc "Toggle TreeMacs" "e" #'+treemacs/toggle)
(map! :leader
      :desc "Toggle vterm popup"
      "v" #'+vterm/toggle)
(map! :leader
      :desc "Terminal in Vertical Split"
      "t t" (lambda () (interactive) (evil-window-vsplit) (+vterm/here nil)))

;; Word Wrapping
;; >>> ArchGodot/OpenCode: EDITED (100 -> 120) -- search "OpenCode" to revert
;; Changed from 100 to 120 so the Pi matches the Mac. One value for both boxes.
(setq-default fill-column 120) ; Set the target wrap column
;; <<< ArchGodot/OpenCode: END

;; Automatically enable visual-fill-column when visual-line-mode is on
(add-hook 'visual-line-mode-hook #'visual-fill-column-mode)
(setq evil-respect-visual-line-mode t)
(after! popup
  (set-popup-rule! "^\\*doom:vterm-popup" :side 'right :size 0.45 :select t :quit nil :ttl nil))
(after! eww
  (setq display-buffer-alist
        '(("\\*eww\\*"
           (display-buffer-in-direction)
           (direction . right) ; Change to 'left' if preferred
           (dedicated . nil)
           (window-width . 0.5)))) ; Adjust width ratio here
)
;; (after! vterm
;;   (setq display-buffer-alist
;;         '(("\\*vterm\\*"
;;            (display-buffer-in-direction)
;;            (direction . right) ; Change to 'left' if preferred
;;            (dedicated . nil)
;;            (window-width . 0.5)))) ; Adjust width ratio here
;; )
;; Should fix j and k to move on visual line instead of physical lines
(with-eval-after-load 'evil-maps
  (define-key evil-motion-state-map (kbd "j") 'evil-next-visual-line)
  (define-key evil-motion-state-map (kbd "k") 'evil-previous-visual-line))

(setq confirm-kill-emacs nil)
;; (after! smartparens
;;   (sp-pair "*" nil :actions :rem))

;; (use-package! pgmacs)

(defun my-apply-terminal-transparency ()
  "Safely force terminal background transparency over active layers."
  (unless (display-graphic-p)
    (set-face-background 'default "unspecified-bg")
    (set-face-background 'line-number "unspecified-bg")
    (set-face-background 'fringe "unspecified-bg")
    ;; Only apply to solaire faces if the solaire-mode package has loaded them
    (when (facep 'solaire-default-face)
      (set-face-background 'solaire-default-face "unspecified-bg"))
    (when (facep 'solaire-line-number-face)
      (set-face-background 'solaire-line-number-face "unspecified-bg"))))

;; Run it safely whenever themes load or solar-mode activates
(add-hook 'doom-load-theme-hook #'my-apply-terminal-transparency)
(after! solaire-mode
  (add-hook 'solaire-mode-hook #'my-apply-terminal-transparency))

;; Global 2-space indentation
(setq-default indent-tabs-mode nil
              tab-width 2
              standard-indent 2)

(setq js-indent-level 2
      typescript-indent-level 2
      json-ts-mode-indent-offset 2
      tsx-ts-mode-indent-offset 2
      typescript-ts-mode-indent-offset 2
      css-indent-offset 2
      web-mode-markup-indent-offset 2
      web-mode-css-indent-offset 2
      web-mode-code-indent-offset 2)


;; Highlight only the current visual (screen) line when lines wrap
(setq hl-line-range-function
      (lambda ()
        (cons (save-excursion (beginning-of-visual-line) (point))
              (save-excursion (end-of-visual-line) (point)))))

;; Route terminal Emacs yanks through tmux OSC 52 to macOS clipboard
(unless (display-graphic-p)
  (defun my/osc52-copy (text &optional _push)
    (let* ((b64 (base64-encode-string (encode-coding-string text 'utf-8) t))
           (osc (if (getenv "TMUX")
                    (format "\ePtmux;\e\e]52;c;%s\a\e\\" b64)
                  (format "\e]52;c;%s\a" b64))))
      (send-string-to-terminal osc)))
  (setq interprogram-cut-function #'my/osc52-copy))

(add-to-list 'auto-mode-alist '("\\.ino\\'" . c++-mode))

(use-package! arduino-mode
  :mode "\\.ino\\'")

;; (map! :nv "J" #'evil-scroll-page-down
;;       :nv "K" #'evil-scroll-page-up)

(map! :nv "J" #'evil-scroll-down
      :nv "K" #'evil-scroll-up)
