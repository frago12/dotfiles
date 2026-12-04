# Custom zshrc sources are stored in ~/.zshrc.d
if [[ -d $HOME/.zshrc.d ]] ; then
  for config in "$HOME"/.zshrc.d/*.bash ; do
    source "$config"
  done
fi
unset -v config

# Autojump (sourcing autojump.sh would load autojump.zsh twice)
[ -f "${HOMEBREW_PREFIX}/share/autojump/autojump.zsh" ] && . "${HOMEBREW_PREFIX}/share/autojump/autojump.zsh"

# Starship (config is symlinked to ~/.config/starship.toml by install.sh)
eval "$(starship init zsh)"

# History
mkdir -p ~/.cache/zsh
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.cache/zsh/history
setopt HIST_IGNORE_DUPS

# Load direnv
eval "$(direnv hook zsh)"

export EDITOR='nvim'

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Go
if command -v go >/dev/null 2>&1; then
  export PATH="$PATH:$(go env GOPATH)/bin"
fi

# Load zsh-syntax-highlighting; should be last.
source "${HOMEBREW_PREFIX}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
