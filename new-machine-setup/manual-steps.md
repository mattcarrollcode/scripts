# Manual steps

Things `bootstrap.sh` can't do for you, because they need a sign-in, a password, or a click in a
privacy prompt. Do them in this order.

## Every Mac

- [ ] **Before running bootstrap:** sign in to your Apple Account in Setup Assistant and turn on
      FileVault.
- [ ] Clone this repo somewhere permanent (for example `~/dev/scripts`). `~/.zshrc` links into it,
      so moving the repo later breaks the link; run `bootstrap.sh` again from the new location.
- [ ] Open a new terminal tab after bootstrap so the new `~/.zshrc` loads.
- [ ] Move secrets from the `~/.zshrc.backup-*` file (if bootstrap made one) into
      `~/.zshrc.local`, or better, read them from 1Password with `op read`. Then delete the backup.
- [ ] Git identity:
      `git config --global user.name "…"` and `git config --global user.email "…"`
- [ ] `gh auth login` (choose HTTPS and let `gh` act as Git's credential helper).
- [ ] Sign in: 1Password, Tailscale, Claude (the desktop app and `claude` in a terminal), Signal.
- [ ] Grant Accessibility access when asked: Rectangle, Maccy, LinearMouse, DockDoor.
- [ ] LinearMouse: set natural scrolling for the trackpad and reverse scrolling for the mouse.

## Mac Mini

An always-on kitchen computer (Studio Display, keyboard, mouse) that also works as a headless dev
box, reached over SSH, Screen Sharing and Claude Remote Control.

### Kitchen computer

- [ ] Use wired Ethernet, and reserve the Mini's IP address on your router.
- [ ] System Settings → Displays: choose a larger-text scale for viewing from across the kitchen.
- [ ] System Settings → Lock Screen: require a password a few minutes after the screen saver
      starts or the display turns off.
- [ ] Add desktop widgets: Calendar, Weather, Reminders (grocery list), Clock.
- [ ] Turn on "Hey Siri" (it uses the Studio Display microphones), and sign in to Home, Music and
      FaceTime.
- [ ] Decide on one account vs. a separate standard account for the household. One account is
      simplest, and Simulator and GUI tools work best in a logged-in session. A second account
      with fast user switching keeps your dev session running in the background, but GUI work in
      that background session is less reliable.

### Remote access

- [ ] System Settings → General → Sharing: turn on **Screen Sharing**. Check that **Remote Login**
      is on (`roles/mini.sh` tries, but may need Full Disk Access for the terminal).
- [ ] Tailscale: sign in, set it to open at login, and turn on MagicDNS in the admin console.
- [ ] On the laptop, copy your key over: `ssh-copy-id mini`. Then run
      `./roles/mini.sh` again on the Mini to switch SSH to key-only logins.
- [ ] **Restart test:** `sudo shutdown -r now`. From the laptop **on the home network**, run
      `ssh <Mini's LAN IP>` and enter your password to unlock FileVault. (Tailscale isn't running
      yet at that point, so this has to come from the home network or a Tailscale subnet router.) Then confirm that:
      - SSH over Tailscale works again (`ssh mini`)
      - Screen Sharing shows a logged-in desktop
      - Claude is running

      For restarts you plan, `sudo fdesetup authrestart` skips the unlock.

### Dev box

- [ ] Xcode: run `xcodes install --latest` (it asks for your Apple Account), then:
      - `sudo xcode-select -s /Applications/Xcode-*.app`
      - `sudo xcodebuild -license accept`
      - `xcodebuild -runFirstLaunch`
      - `xcodebuild -downloadPlatform iOS`
      - `xcodebuild -downloadPlatform watchOS`
- [ ] Xcode → Settings → Accounts: sign in to your developer account (needed for automatic signing).
- [ ] Clone your projects into `~/dev` and install each one's toolchain from its README. Build
      and test each project once **at the Mini's own screen** so you can approve keychain and
      privacy prompts.
- [ ] If `codesign` fails over SSH with `errSecInternalComponent`, run
      `security unlock-keychain ~/Library/Keychains/login.keychain-db` in that session.
- [ ] Pair the iPhone (and Watch) over USB once. In Xcode's Devices window, turn on *Connect via
      network*.
- [ ] Claude Remote Control: start a session with `claude --remote-control` inside `tmux`, then
      open it from the Claude app on your phone.
