#!/usr/bin/env bash
# Set up a Mac. Safe to run again.
set -eo pipefail
cd "$(dirname "$0")"
DIR="$(pwd -P)"

# Xcode Command Line Tools
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "Finish installing the Command Line Tools, then run this script again."
  exit 1
fi

# Homebrew and packages
if [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
brew bundle --file="$DIR/Brewfile"

# ~/.zshrc -> this repo; secrets go in ~/.zshrc.local
if [ "$(readlink "$HOME/.zshrc")" != "$DIR/zshrc" ]; then
  if [ -e "$HOME/.zshrc" ]; then
    mv "$HOME/.zshrc" "$HOME/.zshrc.backup-$(date +%Y%m%d%H%M%S)"
  fi
  ln -s "$DIR/zshrc" "$HOME/.zshrc"
fi
touch "$HOME/.zshrc.local"
chmod 600 "$HOME/.zshrc.local"

# Git
git config --global init.defaultBranch main
git lfs install

# Node (nvm + latest LTS)
if [ ! -s "$HOME/.nvm/nvm.sh" ]; then
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh | PROFILE=/dev/null bash
fi
# shellcheck source=/dev/null
. "$HOME/.nvm/nvm.sh" --no-use
nvm install --lts

# Rust
if [ ! -x "$HOME/.cargo/bin/rustup" ]; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi

# Touch ID for sudo
if [ ! -f /etc/pam.d/sudo_local ]; then
  sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local >/dev/null
fi

# macOS preferences
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -int 64
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
killall Dock Finder || true

echo "Done. Open a new terminal, then finish the steps in README.md."
