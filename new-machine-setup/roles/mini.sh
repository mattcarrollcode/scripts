#!/usr/bin/env bash
# Mac Mini: always-on kitchen computer and headless dev box.
# Called by bootstrap.sh --role mini, or run it on its own:
#   ./roles/mini.sh              apply
#   DRY_RUN=1 ./roles/mini.sh    show what would change
#   MINI_HOSTNAME=kitchen ./roles/mini.sh
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source-path=SCRIPTDIR/..
# shellcheck source=lib.sh
. ./lib.sh

MINI_HOSTNAME="${MINI_HOSTNAME:-mini}"
DISPLAY_SLEEP_MINUTES="${DISPLAY_SLEEP_MINUTES:-15}"
LOCK_SCREEN_CORNER="${LOCK_SCREEN_CORNER:-tr}"   # tl, tr, bl or br

# --- Hostname ------------------------------------------------------------------
log "Hostname: $MINI_HOSTNAME"
for name in HostName LocalHostName ComputerName; do
  if [ "$(scutil --get "$name" 2>/dev/null || true)" = "$MINI_HOSTNAME" ]; then
    note "$name already $MINI_HOSTNAME"
  else
    run sudo scutil --set "$name" "$MINI_HOSTNAME"
  fi
done

# --- Power: never sleep, wake on network, restart after power loss -------------
log "Power (always on; display sleeps after $DISPLAY_SLEEP_MINUTES min)"
current_pmset="$(pmset -g custom 2>/dev/null || pmset -g)"
pmset_args=()
set -- sleep 0 disksleep 0 displaysleep "$DISPLAY_SLEEP_MINUTES" womp 1 autorestart 1 powernap 1
while [ $# -gt 0 ]; do
  key="$1" value="$2"; shift 2
  if printf '%s\n' "$current_pmset" | grep -Eq "^[[:space:]]*${key}[[:space:]]+${value}([[:space:]]|\$)"; then
    note "$key already $value"
  else
    pmset_args+=("$key" "$value")
  fi
done
if [ ${#pmset_args[@]} -gt 0 ]; then
  run sudo pmset -a "${pmset_args[@]}"
fi

# --- Remote Login (SSH) ------------------------------------------------------------
log "Remote Login (SSH)"
if launchctl print system/com.openssh.sshd >/dev/null 2>&1 || nc -z localhost 22 >/dev/null 2>&1; then
  note "already on"
elif is_dry_run; then
  run sudo systemsetup -setremotelogin on
elif ! sudo systemsetup -setremotelogin on; then
  warn "Couldn't turn on Remote Login (the terminal app may need Full Disk Access)."
  warn "Turn it on in System Settings → General → Sharing → Remote Login."
fi

# Key-only SSH, but only once a key is in place, so this can't lock you out.
# The FileVault unlock that runs before login is a separate SSH service;
# test it after this change (see manual-steps.md).
sshd_dropin=/etc/ssh/sshd_config.d/100-key-only.conf
if [ -f "$sshd_dropin" ]; then
  note "key-only SSH already configured ($sshd_dropin)"
elif [ -s "$HOME/.ssh/authorized_keys" ]; then
  run sudo /bin/sh -c "printf '%s\n' 'PasswordAuthentication no' 'KbdInteractiveAuthentication no' > '$sshd_dropin'"
else
  note "skipping key-only SSH: add your laptop's public key to ~/.ssh/authorized_keys, then run this again"
fi

# --- Software updates: security fixes automatic, macOS updates manual -------------
log "Software updates"
su_plist=/Library/Preferences/com.apple.SoftwareUpdate
for pair in "AutomaticCheckEnabled true" "AutomaticDownload true" \
            "CriticalUpdateInstall true" "ConfigDataInstall true" \
            "AutomaticallyInstallMacOSUpdates false"; do
  read -r key value <<< "$pair"
  current="$(defaults read "$su_plist" "$key" 2>/dev/null || true)"
  if { [ "$value" = true ] && [ "$current" = 1 ]; } || { [ "$value" = false ] && [ "$current" = 0 ]; }; then
    note "$key already $value"
  else
    run sudo defaults write "$su_plist" "$key" -bool "$value"
  fi
done

# --- Lock screen from a hot corner ---------------------------------------------------
log "Hot corner ($LOCK_SCREEN_CORNER) locks the screen"
CHANGED_DEFAULTS=0
set_default com.apple.dock "wvous-$LOCK_SCREEN_CORNER-corner" int 13      # 13 = Lock Screen
set_default com.apple.dock "wvous-$LOCK_SCREEN_CORNER-modifier" int 0
if [ "$CHANGED_DEFAULTS" = 1 ] && ! is_dry_run; then
  killall Dock 2>/dev/null || true
fi
