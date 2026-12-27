;; ~/.config/agent-box/base.scm -- tools every sandbox gets.
(specifications->manifest
 '("bash" "coreutils" "findutils" "diffutils" "grep" "sed" "gawk"
   "which" "less" "ncurses" "procps" "tar" "gzip" "patch" "make"
   "git" "curl" "nss-certs" "ripgrep" "node" "neovim" "gcc-toolchain" "python"))
