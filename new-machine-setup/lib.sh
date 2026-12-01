# shellcheck shell=bash
# Shared helpers for bootstrap.sh, macos-defaults.sh and roles/*.sh.
# Source it; don't run it. Set DRY_RUN=1 to print commands instead of running them.

DRY_RUN="${DRY_RUN:-0}"

log() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
note() { printf '    %s\n' "$*"; }
warn() { printf '\033[33m    ! %s\033[0m\n' "$*" >&2; }

# Run a command, or print it in dry-run mode.
run() {
  if [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

is_dry_run() { [ "$DRY_RUN" = 1 ]; }

# Write a `defaults` value only when it differs, so re-runs are quiet.
# Usage: set_default <domain> <key> <type> <value>
#   type is one of: bool int float string
set_default() {
  local domain="$1" key="$2" type="$3" value="$4" current value_cmp
  current="$(defaults read "$domain" "$key" 2>/dev/null || true)"
  if [ "$type" = bool ]; then
    case "$value" in true) value_cmp=1 ;; *) value_cmp=0 ;; esac
  else
    value_cmp="$value"
  fi
  if [ "$current" = "$value_cmp" ]; then
    note "$domain $key already $value"
    return 0
  fi
  run defaults write "$domain" "$key" "-$type" "$value"
  # shellcheck disable=SC2034  # read by the scripts that source this file
  CHANGED_DEFAULTS=1
}
