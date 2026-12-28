;; This manifest lists the packages and files that every sandbox gets.
;; Guix Home installs it as ~/.config/agent-box/base.scm.
;; But it adds comments to the end of the installed file so that `guix shell` notices changed files.
;; See `agent-box-base` in home.scm.
(use-modules (guix gexp))

(define (agent-box-file name)
  "Return the file NAME from ~/.config/agent-box, to be copied into the sandbox."
  ;; Guix Home installs each file in ~/.config/agent-box as a symlink to the store.
  ;; In the store, the files are not in the same directory as this manifest.
  ;; A path relative to this manifest would therefore not work.
  ;; We use the absolute path instead and resolve the symlink.
  (local-file (canonicalize-path
               (string-append (getenv "HOME") "/.config/agent-box/" name))
              name))

;; NOTE-FHS:
;; The files below require `guix shell` to run with -F (--emulate-fhs), as `agent-box.sh` does.
;; This option creates directories such as /bin, /etc and /usr in the sandbox.
;; It fills them from the profile, which contains everything in this manifest.
;; Without this option:
;; - the scripts do not start because /usr/bin/env is missing.
;; - Claude Code does not find its instructions and settings in /etc/claude-code (generated below).

(define scripts
  (list (agent-box-file "sandbox-install-claude.sh")
        (agent-box-file "sandbox-install-crit.sh")))

;; The scripts:
;; - must be in "bin" because only that directory is in PATH.
;; - are made executable here because `local-file` does not keep permissions by default.
;; Also see NOTE-FHS.
(define sandbox-scripts
  (manifest-entry
    (name "agent-box-sandbox-scripts")
    (version "0")
    (item
     (computed-file "agent-box-sandbox-scripts"
       #~(let ((bin (string-append #$output "/bin/")))
           (mkdir #$output)
           (mkdir bin)
           #$@(map (lambda (file)
                     #~(let ((target (string-append bin #$(local-file-name file))))
                         (copy-file #$file target)
                         (chmod target #o555)))
                   scripts))))))

;; These files are merged into /etc/claude-code/CLAUDE.md below.
(define instructions
  (list (agent-box-file "sandbox.md")
        (agent-box-file "writing-style.md")
        (agent-box-file "commit-review.md")))

;; Claude Code reads these files from /etc/claude-code in every project:
;; - CLAUDE.md contains the instructions.
;;   Claude Code does not read other instruction files in that directory by default.
;;   We therefore merge the individual files into CLAUDE.md.
;;   If we imported them with "@FILE", Claude would ask for approval in every project.
;; - managed-settings.json contains the settings.
;;   They override all other settings, such as those in ~/.claude/settings.json.
;; Also see NOTE-FHS.
(define claude-config
  (manifest-entry
    (name "agent-box-claude-config")
    (version "0")
    (item
     (computed-file "agent-box-claude-config"
       #~(begin
           (use-modules (ice-9 binary-ports))
           (mkdir #$output)
           (mkdir (string-append #$output "/etc"))
           (mkdir (string-append #$output "/etc/claude-code"))
           (copy-file
            #$(agent-box-file "claude-settings.json")
            (string-append #$output "/etc/claude-code/managed-settings.json"))
           (call-with-output-file
               (string-append #$output "/etc/claude-code/CLAUDE.md")
             (lambda (out)
               (for-each (lambda (file)
                           (put-bytevector
                            out (call-with-input-file file get-bytevector-all))
                           (newline out))
                         (list #$@instructions)))))))))

(concatenate-manifests
 (list
  (manifest (list sandbox-scripts claude-config))
  (specifications->manifest
   '("bash" "coreutils" "findutils" "diffutils" "grep" "sed" "gawk"
     "which" "less" "ncurses" "procps" "tar" "gzip" "patch" "make"
     "git" "curl" "jq" "nss-certs" "ripgrep" "node" "neovim" "gcc-toolchain" "python"))))
