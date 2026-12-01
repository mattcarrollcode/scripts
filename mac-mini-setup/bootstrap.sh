#!/usr/bin/env bash
# Set up the Mac Mini as an always-on, headless dev box.
# Run new-machine-setup/bootstrap.sh first. Safe to run again.
set -eo pipefail

# Hostname
sudo scutil --set HostName mini
sudo scutil --set LocalHostName mini
sudo scutil --set ComputerName mini

# Never sleep, display sleeps after 5 minutes, wake for network, restart after power loss
sudo pmset -a sleep 0 disksleep 0 displaysleep 5 womp 1 autorestart 1 powernap 1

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

echo "Done. Finish the steps in README.md."
