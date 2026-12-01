# Mac Mini setup

1. Finish [new-machine-setup](../new-machine-setup) first.
2. Connect Ethernet and reserve the Mini's IP address on your router.
3. Run the setup script:

   ```bash
   ~/dev/scripts/mac-mini-setup/bootstrap.sh
   ```

4. In System Settings → General → Sharing, turn on Screen Sharing. Turn on Remote Login too if
   the script couldn't.
5. Set Tailscale to open at login, and turn on MagicDNS in the Tailscale admin console.
6. From your laptop, run `ssh-copy-id mini`. Then run `bootstrap.sh` again on the Mini to turn
   off SSH password logins.
7. In System Settings → Lock Screen, require a password a few minutes after the display turns off.
8. In System Settings → Displays, pick a larger text size.
9. Add desktop widgets (Calendar, Weather, Reminders, Clock). Turn on "Hey Siri", and sign in to
   Home, Music and FaceTime.
10. Pair your iPhone over USB once. In Xcode → Window → Devices and Simulators, turn on
    *Connect via network*.
11. Build and test each project once at the Mini's own screen, so you can approve keychain and
    privacy prompts.
12. Test a restart:
    1. Run `sudo shutdown -r now`.
    2. From your laptop **on the home network**, run `ssh <Mini's LAN IP>` and enter your
       password to unlock FileVault.
    3. Check that `ssh mini`, Screen Sharing and Claude all work again.

    For planned restarts, use `sudo fdesetup authrestart`, which skips the unlock.
13. Start Claude for remote use: run `tmux`, `cd` into a project, run `claude --remote-control`,
    then open the session from the Claude app on your phone.
