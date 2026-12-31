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

(define scripts
  (list (agent-box-file "sandbox-install-claude.sh")
        (agent-box-file "sandbox-install-crit.sh")
        (agent-box-file "claude-compare-rule.sh")))

;; The scripts:
;; - must be in "bin" because only that directory is in PATH.
;; - are made executable here because `local-file` does not keep permissions by default.
;; - need the option -F (--emulate-fhs) of `guix shell`, which `agent-box.sh` uses.
;;   Without it, they do not start because /usr/bin/env is missing.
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

(concatenate-manifests
 (list
  (manifest (list sandbox-scripts))
  ;; The sandbox has no access to the Guix daemon of the host.
  ;; `guix repl` and `guix show` work without it, but `guix build` and `guix shell` do not.
  (specifications->manifest
   '("bash" "coreutils" "findutils" "diffutils" "grep" "sed" "gawk"
     "which" "less" "ncurses" "procps" "tar" "gzip" "patch" "make"
     "git" "curl" "jq" "nss-certs" "ripgrep" "node" "neovim" "gcc-toolchain" "python"
     "guix" "shellcheck" "util-linux"))))
