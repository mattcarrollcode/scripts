#!/usr/bin/env bash
# macOS preferences shared by every Mac. These match the MacBook Pro as of 2026-11.
# Safe to re-run: each value is written only when it differs.
#   ./macos-defaults.sh            apply
#   DRY_RUN=1 ./macos-defaults.sh  show what would change
set -euo pipefail
cd "$(dirname "$0")"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. ./lib.sh

CHANGED_DEFAULTS=0

log "Dock"
set_default com.apple.dock autohide bool true
set_default com.apple.dock tilesize int 64

log "Finder"
set_default NSGlobalDomain AppleShowAllExtensions bool true
set_default com.apple.finder FXPreferredViewStyle string Nlsv   # list view

log "Typing"
set_default NSGlobalDomain NSAutomaticSpellingCorrectionEnabled bool false
set_default NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled bool false
set_default NSGlobalDomain NSAutomaticDashSubstitutionEnabled bool false

log "Trackpad: tap to click"
set_default com.apple.AppleMultitouchTrackpad Clicking bool true
set_default com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking bool true

if [ "$CHANGED_DEFAULTS" = 1 ] && ! is_dry_run; then
  killall Dock Finder 2>/dev/null || true
fi
