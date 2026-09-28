typeset -g POWERLEVEL9K_INSTANT_PROMPT=off

export AWS_PAGER=""

# PATH
export PATH="$HOME/.local/bin:$HOME/go/bin:${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# Completions
fpath=($HOME/.docker/completions $fpath)
autoload -Uz compinit && compinit

# Shell scripts
[[ -f ~/.local/bin/aws.sh ]] && source ~/.local/bin/aws.sh
[[ -f ~/.local/bin/switch.sh ]] && source ~/.local/bin/switch.sh

# Powerlevel10k
source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# fzf
eval "$(fzf --zsh)"

# Aliases
alias vim="nvim"
alias k='kubectl'
alias ts='tailscale'
alias g='git'
alias ga='git add'
alias gc='git commit'
alias gco='git checkout'
alias gd='git diff'
alias gl='git pull'
alias gp='git push'
alias gst='git status'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate'

# GitHub CLI token
export GH_TOKEN="$(gh auth token 2>/dev/null)"


# AI tooling
export OPENAI_API_KEY="sk-na"
export OPENAI_BASE_URL="http://ai/v1"

# Tool-managed PATH additions
[[ -d "$HOME/.rd/bin" ]] && export PATH="$HOME/.rd/bin:$PATH"
[[ -d "$HOME/.codeium/windsurf/bin" ]] && export PATH="$HOME/.codeium/windsurf/bin:$PATH"
[[ -d "$HOME/.lmstudio/bin" ]] && export PATH="$HOME/.lmstudio/bin:$PATH"
[[ -d "$HOME/.opencode/bin" ]] && export PATH="$HOME/.opencode/bin:$PATH"
[[ -f "$HOME/.nebius/path.zsh.inc" ]] && source "$HOME/.nebius/path.zsh.inc"
[[ -f "$HOME/.nebius/completion.zsh.inc" ]] && source "$HOME/.nebius/completion.zsh.inc"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/rajsingh/.lmstudio/bin"
# End of LM Studio CLI section
alias obsidian="/opt/homebrew/bin/obsidian-cli"
