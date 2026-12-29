# Bash initialization for interactive non-login shells and
# for remote shells (info "(bash) Bash Startup Files").

# Export 'SHELL' to child processes.  Programs such as 'screen'
# honor it and otherwise use /bin/sh.
export SHELL

if [[ $- != *i* ]]
then
    # We are being invoked from a non-interactive shell.  If this
    # is an SSH session (as in "ssh host command"), source
    # /etc/profile so we get PATH and other essential variables.
    [[ -n "$SSH_CLIENT" ]] && source /etc/profile

    # Don't do anything else.
    return
fi

# Source the system-wide file.
[ -f /etc/bashrc ] && source /etc/bashrc

# alias ls='ls -p --color=auto'
# alias ll='ls -l'
# alias grep='grep --color=auto'
# alias ip='ip -color=auto'

export HELIX_RUNTIME="${HOME}/zk/store/2026-09-30_19.56.55.053_UTC--slim@sliook.org/helix/runtime"

# Change between a repository and its agent clone.
agent-box-cd() {
    local dir
    dir="$(agent-box-other-path.sh)" && cd -- "$dir"
}
