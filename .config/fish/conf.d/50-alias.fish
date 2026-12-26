# Needed by non-interactive shells as well, so defined outside the guard.
alias beep='afplay /System/Library/Sounds/Glass.aiff'
alias myip='curl https://checkip.amazonaws.com/'

if status is-interactive
    # Default overrides, flag wrappers, and names that take a trailing argument,
    # where in-place expansion would only add noise.
    alias grep='grep --color=auto'
    alias l='ls -CF'
    alias la='ls -A'
    alias ll='ls -alF'
    alias ls='ls --color=auto'
    alias reload='clear && exec $SHELL -l'
    alias ta='tmux attach -t'
    alias tk='tmux kill-session -t'
    alias tl='tmux ls'
    alias tn='tmux new -s'
    alias view='nvim -R'
end
