# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
export PATH=$HOME/.bin:/usr/local/bin:/usr/local/mongodb/bin:$PATH
export PATH=$HOME/.asdf/installs/rust/1.74.0/bin:$PATH
export PATH=$HOME/.usr/local/bin:$PATH

set -o vi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="powerlevel10k/powerlevel10k"

HIST_STAMPS="yyyy-mm-dd"
HISTFILE=~/.zsh_history
HISTSIZE=10000000
SAVEHIST=10000000

setopt EXTENDED_HISTORY      # Write timestamps to history file
setopt SHARE_HISTORY         # Share history between all sessions
setopt HIST_IGNORE_ALL_DUPS  # Delete old recorded entry if new entry is a duplicate
setopt HIST_REDUCE_BLANKS    # Remove superfluous blanks from history

plugins=(
    # direnv
    git
    zsh-autosuggestions
    golang
    z
    docker
    kubectl
    python
    react-native
    terraform
    helm
    fzf
    jj
)

source $ZSH/oh-my-zsh.sh

alias ll="ls -l"
alias cat="bat"
alias t="tmux"
# Neovim
alias vim="nvim"
export EDITOR="nvim"
alias k=kubectl

# TODO: this should only be run if kubectl is installed
# source <(kubectl completion zsh)
alias kctx=kubectx
alias kns=kubens

alias nix-shell="nix-shell --run 'zsh'"

alias tyrd='tmux neww -c "#{pane_current_path}" "yarn run dev"'
alias tgrm='tmux neww -c "#{pane_current_path}" "go run ./cmd/*/main.go && sleep 10"'
alias tdbg='tmux neww -c "#{pane_current_path}" "/home/crang/.asdf/installs/golang/1.20.7/packages/bin/dlv debug ./cmd/*/main.go && sleep 10"'
# Prefer tmux when set so tmux nested inside Rex still opens a tmux window
tw() {
  if [ -n "$TMUX" ]; then
    tmux neww -c "$PWD" "$@"
  elif [ -n "$REX_BLOCK" ] && [ $# -gt 0 ]; then
    rex window new -c "$PWD" --interactive -- "$@"
  elif [ -n "$REX_BLOCK" ]; then
    rex window new -c "$PWD"
  else
    echo "tw: not in tmux or rex" >&2
    return 1
  fi
}

alias glow="glow -p"

export PROGDEV="$HOME/progdev"
export GITHUBPATH="$PROGDEV/github.com"
export CRGHPATH="$GITHUBPATH/christianrang"
export NOTES="$HOME/notes/"

# export DEVPATHS="/home/crang/progdev/github.com/christianrang /home/crang/progdev/gitlab.rang-corp.com/crang /home/crang/progdev/soft.rang/southernfibernet /home/crang/Documents/projects"

export GOPATH="$PROGDEV/go"
export PATH="$PATH:$GOPATH/bin"

. "$HOME/.asdf/asdf.sh"

# Source other RC's depending on system I'm using
# for WSL
if [ -f ~/.wslrc ]; then source ~/.wslrc; fi

if [[ "$OSTYPE" == linux* ]]; then
  alias open=xdg-open
  alias xclip="xclip -sel clip"

  airpodsctl() {
    local address="${AIRPODS_ADDRESS:-$(bluetoothctl devices | awk '/AirPods/ {print $2; exit}')}"
    case "$1" in
      connect|c) bluetoothctl connect "$address" ;;
      disconnect|d) bluetoothctl disconnect "$address" ;;
      *)
        echo "airpodsctl [SUBCOMMAND]
  connect     connects airpods
  disconnect  disconnects airpods"
        ;;
    esac
  }
fi

if [ -f ~/.macrc ]; then source ~/.macrc; fi

if [ ! -d $PROGDEV ]; then mkdir -p $PROGDEV; fi
if [ ! -d $GITHUBPATH ]; then mkdir -p $GITHUBPATH; fi
if [ ! -d $CRGHPATH ]; then mkdir -p $CRGHPATH; fi
if [ ! -d $NOTES ]; then mkdir -p $NOTES; fi

if [ ! -d ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions ]; then 
    git clone --quiet https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
fi

if [ ! -d ~/.asdf ]; then 
    git clone --quiet https://github.com/asdf-vm/asdf.git ~/.asdf --branch v0.12.0
fi

export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

export CHEAT_USE_FZF=true

[ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ] && . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"

# alias mods="OPENAI_API_KEY=$(pass show openai/api_key) mods"

typeset -g POWERLEVEL9K_INSTANT_PROMPT=off
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

export MANPAGER="sh -c 'col -bx | bat -l man -p'"

alias gh='GIT_DIR=`jj git root` gh'

alias tmproj='TMP=$(mktemp -d); cp -r ~/templates/`ls ~/templates | fzf`/* $TMP && echo $TMP'
