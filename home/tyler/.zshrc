HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000
setopt notify
unsetopt autocd beep

bindkey -v
zstyle :compinstall filename '/home/tyler/.zshrc'
autoload -Uz compinit
compinit

COMPLETION_WAITING_DOTS="true"
CASE_SENSITIVE="false"
bindkey '^R' history-incremental-search-backward

export BAT_THEME='gruvbox-dark'

# Aliases

## Replacements
alias ls='eza --group-directories-first'
alias cat='bat --paging=never'

## Files
alias ..='cd ..'
alias l='ls -la --git --group-directories-first'
alias lt='ls --tree --level=2'
alias md='mkdir -p'
alias rd='rmdir'

## Git
alias gst='git status'
alias glo='git log'
alias ga='git add'
alias gapa='git add -p'
alias gcm='git commit -m'
alias gp='git push'

## Shortcuts
alias v='nvim'

## Config
alias vzs='vim ~/.zshrc'
alias szs='source ~/.zshrc'
alias czs='cat ~/.zshrc'
alias vimrc='vim ~/.vimrc'

# Path
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

