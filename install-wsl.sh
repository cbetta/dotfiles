#!/bin/bash
# install.sh for WSL (Ubuntu) on Windows. Run from the clone in ~/personal/dotfiles; safe to re-run.
# Asks for your Linux password once, at the start.
set -euo pipefail
cd "$(dirname "$0")"

# Build tools, zsh and pyenv's build dependencies, and zsh as the login shell
# (both need sudo, so they come first, before its cached password expires)
sudo apt-get update
sudo apt-get install -y build-essential procps curl file git zsh unzip \
  libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libncursesw5-dev \
  xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev
[ "$(getent passwd "$USER" | cut -d: -f7)" = "$(command -v zsh)" ] || sudo chsh -s "$(command -v zsh)" "$USER"

# Homebrew
if [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

# Brewfile without what only runs on macOS (casks, App Store apps, displayplacer); the apps come from winget on Windows
grep -vE '^(cask|mas) |"displayplacer"|"mas"' Brewfile > /tmp/Brewfile.linux
brew bundle --file=/tmp/Brewfile.linux

# Dotfiles
mkdir -p ~/code
RCRC=rcrc rcup -v

# Node (LTS) and Python (latest)
export NVM_DIR="$HOME/.nvm"
mkdir -p "$NVM_DIR"
set +eu # nvm doesn't support set -e
source "$(brew --prefix nvm)/nvm.sh"
nvm install --lts && nvm alias default 'lts/*'
set -eu
pyenv install --skip-existing 3
pyenv global "$(pyenv latest 3)"

echo "Done. Open a new terminal tab. In 1Password on Windows: Settings → Developer → Use the SSH agent, and Integrate with WSL (see README)."
