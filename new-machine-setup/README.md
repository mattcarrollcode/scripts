# New machine setup

1. In Setup Assistant, sign in to your Apple Account and turn on FileVault.
2. Clone this repo and run the setup script:

   ```bash
   git clone https://github.com/mattcarrollcode/scripts.git ~/dev/scripts
   ~/dev/scripts/new-machine-setup/bootstrap.sh
   ```

3. Open a new terminal. If the script saved a `~/.zshrc.backup-*` file, move any secrets from it
   into `~/.zshrc.local`, then delete the backup.
4. Set your Git identity:

   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```

5. Run `gh auth login`.
6. Sign in to 1Password, Tailscale, Claude (the app, and `claude` in a terminal) and Signal.
7. Grant Accessibility access to Rectangle, Maccy, LinearMouse and DockDoor.
8. In LinearMouse, turn on natural scrolling for the trackpad and reverse scrolling for the mouse.
9. Install Xcode from the App Store, then run:

   ```bash
   sudo xcode-select -s /Applications/Xcode.app
   sudo xcodebuild -license accept
   xcodebuild -runFirstLaunch
   xcodebuild -downloadPlatform iOS
   ```

10. In Xcode → Settings → Accounts, sign in to your developer account.
