#!/usr/bin/env bash
# Set up the Mac Mini as an always-on kitchen computer and headless dev box.
# Run new-machine-setup/bootstrap.sh first. Safe to run again.
set -eo pipefail
cd "$(dirname "$0")"

eval "$(/opt/homebrew/bin/brew shellenv)"
brew bundle --file=Brewfile

# Hostname
sudo scutil --set HostName mini
sudo scutil --set LocalHostName mini
sudo scutil --set ComputerName mini

# Never sleep, display sleeps after 15 minutes, wake for network, restart after power loss
sudo pmset -a sleep 0 disksleep 0 displaysleep 15 womp 1 autorestart 1 powernap 1

# Remote Login (SSH)
sudo systemsetup -setremotelogin on ||
  echo "Turn on Remote Login in System Settings → General → Sharing."

# Key-only SSH, once a key is installed
if [ -s "$HOME/.ssh/authorized_keys" ]; then
  printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\n' |
    sudo tee /etc/ssh/sshd_config.d/100-key-only.conf >/dev/null
fi

# Install security updates automatically; install macOS updates manually
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false

# Top-right hot corner locks the screen
defaults write com.apple.dock wvous-tr-corner -int 13
defaults write com.apple.dock wvous-tr-modifier -int 0
killall Dock || true

echo "Done. Finish the steps in README.md."
