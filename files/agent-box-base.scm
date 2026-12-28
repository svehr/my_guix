;; This manifest lists the packages and files that every sandbox gets.
;; Guix Home installs it as ~/.config/agent-box/base.scm.
(use-modules (guix gexp))

(define (agent-box-file name)
  "Return the file NAME from ~/.config/agent-box, to be copied into the sandbox."
  ;; We need to "resolve" the path first because this manifest file (~/.config/agent-box/base.scm) is a symlink to the guix store.
  ;; (It was put into ~/.config/agent-box by guix home.)
  ;; The files in the "~/.config/agent-box" directory are not in the same directory in the store (after resolving the symlink).
  ;; So simply doing `(local-file NAME)` would not work.
  (local-file (canonicalize-path
               (string-append (getenv "HOME") "/.config/agent-box/" name))
              name))

;; NOTE-FHS:
;; The files below require `guix shell` to run with -F (--emulate-fhs).
;; `agent-box.sh` uses this option.
;; It creates directories such as /bin, /etc and /usr in the sandbox.
;; It fills them from the profile, which contains everything in this manifest.
;; Without it:
;; - the scripts do not start because /usr/bin/env is missing.
;; - Claude ignores its instructions because it does not find /etc/claude-code/CLAUDE.md (generated below)

(define scripts
  (list (agent-box-file "sandbox-install-claude.sh")
        (agent-box-file "sandbox-install-crit.sh")))

;; The scripts have to be in "bin" because only that directory is in the PATH.
;; They are made executable here because `local-file` does not keep permissions.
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

;; Claude Code follows these instructions in every project.
(define instructions
  (list (agent-box-file "writing-style.md")))

;; Claude Code reads /etc/claude-code/CLAUDE.md in every project.
;; It does not read other files in that directory by default.
;; We therefore merge the individual files into CLAUDE.md.
;; If we imported them with "@FILE", Claude would ask for approval in every project.
;; Also see NOTE-FHS.
(define claude-instructions
  (manifest-entry
    (name "agent-box-claude-instructions")
    (version "0")
    (item
     (computed-file "agent-box-claude-instructions"
       #~(begin
           (use-modules (ice-9 binary-ports))
           (mkdir #$output)
           (mkdir (string-append #$output "/etc"))
           (mkdir (string-append #$output "/etc/claude-code"))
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
  (manifest (list sandbox-scripts claude-instructions))
  (specifications->manifest
   '("bash" "coreutils" "findutils" "diffutils" "grep" "sed" "gawk"
     "which" "less" "ncurses" "procps" "tar" "gzip" "patch" "make"
     "git" "curl" "nss-certs" "ripgrep" "node" "neovim" "gcc-toolchain" "python"))))
