source /usr/share/git/git-prompt.sh

export PATH=$HOME/Scripts:$PATH

alias ls="ls --color"
alias sudo="sudo-rs"

PS1="\[\033[1;34m\]\W\$(__git_ps1 '\[\033[1;32m\]:git(\[\033[1;31m\]%s\[\033[1;32m\])')\[\033[1;0m\] > "

