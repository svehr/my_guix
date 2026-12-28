;; ~/.config/agent-box/base.scm -- tools every sandbox gets.
(use-modules (guix gexp))

;; Our own scripts in ~/.config/agent-box. Guix Home puts links to the store
;; there, this file included, so names relative to this file don't work.
(define (script name)
  (local-file (canonicalize-path
               (string-append (getenv "HOME") "/.config/agent-box/" name))
              name))

(define scripts
  (list (script "sandbox-install-claude.sh")
        (script "sandbox-install-crit.sh")))

;; A directory with a "bin" that holds the scripts, made executable.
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
  (specifications->manifest
   '("bash" "coreutils" "findutils" "diffutils" "grep" "sed" "gawk"
     "which" "less" "ncurses" "procps" "tar" "gzip" "patch" "make"
     "git" "curl" "nss-certs" "ripgrep" "node" "neovim" "gcc-toolchain" "python"))))
