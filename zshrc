# tabs (prints to the terminal, so run it before anything else)
[[ -t 1 ]] && tabs -2

# Homebrew, in case zprofile didn't run (non-login shells); Apple silicon, Intel or Linux (WSL)
if [[ -z $HOMEBREW_PREFIX ]]; then
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [[ -x $brew ]] && eval "$($brew shellenv)" && break
  done
  unset brew
fi

# Completion
autoload -Uz compinit && compinit

# Plugins
source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Prompt (config in ~/.config/starship.toml)
eval "$(starship init zsh)"

# Key bindings
bindkey '^E' autosuggest-accept
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

setopt histignorespace

# History file (zsh keeps none unless HISTFILE is set; macOS's /etc/zshrc sets it, Fedora's doesn't)
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history inc_append_history hist_ignore_dups

# Directory jumping: `z proj` goes to the best match, `zi` picks from a list
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# Searchable history on Ctrl-R (config in ~/.config/atuin); Up keeps the prefix search above
command -v atuin >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# Per-project environment from .envrc (run `direnv allow` once in each project)
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# Editor
export EDITOR='nvim'

# Allow ctrl-s in vim
alias vim="stty stop '' -ixoff ; nvim"
# `Frozing' tty, so after any command terminal settings will be restored
ttyctl -f

# iTerm2 shell integration
[[ $TERM_PROGRAM == iTerm.app ]] && test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

iterm2_print_user_vars() {
  # extend this to add whatever
  # you want to have printed out in the status bar
  iterm2_set_user_var nodeVersion $(node -v)
  iterm2_set_user_var pwd $(pwd)
}

# colored cat command
alias cat='bat'

# ls
alias l='ls -lah'
alias ll='ls -lh'
alias la='ls -lAh'

# git
alias gco="git checkout"
alias gcoi="git checkout --ignore-other-worktrees"
alias gst="git status"
alias gb="gh browse"

# colourise common commands (diff, make, ping, traceroute, ...)
[[ -s "$HOMEBREW_PREFIX/etc/grc.zsh" ]] && source "$HOMEBREW_PREFIX/etc/grc.zsh"

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ] && . "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
[ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ] && . "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
# --no-rehash: a rehash on startup can hang for 60s if a killed one left ~/.pyenv/shims/.pyenv-shim
# behind. Run `pyenv rehash` after installing a Python or a package that adds executables.
command -v pyenv >/dev/null && eval "$(pyenv init - zsh --no-rehash)"

export PATH="$HOME/.local/bin:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"
[[ -d $BUN_INSTALL/bin ]] && export PATH="$BUN_INSTALL/bin:$PATH"
[[ -s $BUN_INSTALL/_bun ]] && source "$BUN_INSTALL/_bun"

# Android: Android Studio's JDK and the SDK, so ./gradlew, adb and emulator work outside Android Studio
[[ -d "/Applications/Android Studio.app/Contents/jbr/Contents/Home" ]] && export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export ANDROID_HOME="$HOME/Library/Android/sdk"
[[ -d $ANDROID_HOME ]] && export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

# Claude Code against a local model in LM Studio
export LOCAL_MODEL="qwen/qwen3.6-35b-a3b"
claude-local() {
  ANTHROPIC_BASE_URL=http://localhost:1234 \
  ANTHROPIC_AUTH_TOKEN=lmstudio \
  ANTHROPIC_DEFAULT_OPUS_MODEL="$LOCAL_MODEL" \
  ANTHROPIC_DEFAULT_SONNET_MODEL="$LOCAL_MODEL" \
  ANTHROPIC_DEFAULT_HAIKU_MODEL="$LOCAL_MODEL" \
  CLAUDE_CODE_MAX_CONTEXT_TOKENS=131072 \
  CLAUDE_CODE_MAX_OUTPUT_TOKENS=16384 \
  CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 \
  claude --model "$LOCAL_MODEL" --strict-mcp-config --mcp-config '{"mcpServers":{}}' "$@"
}

# WSL: 1Password on Windows provides SSH, commit signing and Git credentials.
# Windows' own OpenSSH, by full path: Git for Windows' copies come first in PATH and can't reach 1Password.
# Git config from the environment overrides gitconfig's macOS paths (see wsl/git-ssh-sign).
if [[ -n $WSL_DISTRO_NAME ]]; then
  alias ssh='/mnt/c/Windows/System32/OpenSSH/ssh.exe'
  alias ssh-add='/mnt/c/Windows/System32/OpenSSH/ssh-add.exe'
  export GIT_CONFIG_COUNT=4
  export GIT_CONFIG_KEY_0=gpg.ssh.program   GIT_CONFIG_VALUE_0="$HOME/personal/dotfiles/wsl/git-ssh-sign"
  export GIT_CONFIG_KEY_1=core.sshCommand   GIT_CONFIG_VALUE_1=/mnt/c/Windows/System32/OpenSSH/ssh.exe
  # Credential helpers add up: an empty one clears gitconfig's osxkeychain first
  export GIT_CONFIG_KEY_2=credential.helper GIT_CONFIG_VALUE_2=''
  export GIT_CONFIG_KEY_3=credential.helper GIT_CONFIG_VALUE_3='/mnt/c/Program\ Files/Git/mingw64/bin/git-credential-manager.exe'
fi

# Anything only this Mac needs (work tools, installer PATH lines); not in the repo
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Syntax highlighting wraps the ZLE widgets defined so far, so it loads after everything else
source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
