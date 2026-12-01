#!/usr/bin/env bash
# Set up a Mac from scratch, or bring an existing one up to date.
# Every step checks first, so it is safe to run again.
#
#   ./bootstrap.sh --role mini             Mac Mini (kitchen + headless dev box)
#   ./bootstrap.sh --role laptop           MacBook Pro
#   ./bootstrap.sh --role mini --dry-run   print what would change; change nothing
# Messages mention ~ and $(...) literally on purpose.
# shellcheck disable=SC2088,SC2016
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

NVM_VERSION="v0.41.0"
PYTHON_VERSION="3.12"
BREW="/opt/homebrew/bin/brew"
ROLE=""

usage() {
  sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --role) ROLE="${2:-}"; shift 2 ;;
    --role=*) ROLE="${1#--role=}"; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage 0 ;;
    *) warn "Unknown argument: $1"; usage 1 ;;
  esac
done
export DRY_RUN

case "$ROLE" in
  mini|laptop) ;;
  *) warn "Pass --role mini or --role laptop."; usage 1 ;;
esac

[ "$(uname -s)" = Darwin ] || { warn "This script is for macOS."; exit 1; }
[ "$(id -u)" != 0 ] || { warn "Run as your user, not root. It asks for sudo when it needs it."; exit 1; }

is_dry_run && log "Dry run for role '$ROLE': nothing will be changed"

# --- Xcode Command Line Tools ------------------------------------------------
step_command_line_tools() {
  log "Xcode Command Line Tools"
  if xcode-select -p >/dev/null 2>&1; then
    note "installed at $(xcode-select -p)"
    return
  fi
  run xcode-select --install
  if ! is_dry_run; then
    warn "Finish the Command Line Tools installer window, then run this script again."
    exit 1
  fi
}

# --- Homebrew ------------------------------------------------------------------
step_homebrew() {
  log "Homebrew"
  if [ -x "$BREW" ]; then
    note "installed"
  else
    run /bin/bash -c 'curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh | /bin/bash'
  fi
  if [ -x "$BREW" ]; then
    eval "$("$BREW" shellenv)"
  fi
}

bundle() {
  local file="$1"
  if ! [ -x "$BREW" ]; then
    note "would run: brew bundle install --file=$file"
    return
  fi
  if is_dry_run; then
    note "Not yet installed from $(basename "$file") (apps you installed by hand are adopted, not reinstalled):"
    local missing
    missing="$(HOMEBREW_NO_AUTO_UPDATE=1 "$BREW" bundle check --no-upgrade --verbose --file="$file" 2>&1 \
      | grep '^→' || true)"
    if [ -n "$missing" ]; then
      printf '%s\n' "$missing" | sed 's/^/      /'
    else
      note "  nothing; everything is installed"
    fi
  elif ! "$BREW" bundle install --file="$file"; then
    warn "Some entries in $(basename "$file") failed (see above). Fix them and run this script again."
  fi
}

step_brew_bundle() {
  log "Homebrew packages"
  bundle "$SCRIPT_DIR/Brewfile"
  if [ -f "$SCRIPT_DIR/Brewfile.$ROLE" ]; then
    bundle "$SCRIPT_DIR/Brewfile.$ROLE"
  fi
}

# --- Shell ---------------------------------------------------------------------
ZSHRC_BACKUP=""

step_shell() {
  log "Shell (~/.zshrc)"
  local src="$SCRIPT_DIR/zshrc" dest="$HOME/.zshrc" local_rc="$HOME/.zshrc.local"

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    note "~/.zshrc already links to this repo"
  else
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      ZSHRC_BACKUP="$dest.backup-$(date +%Y%m%d-%H%M%S)"
      run mv "$dest" "$ZSHRC_BACKUP"
    fi
    run ln -s "$src" "$dest"
  fi

  if [ -e "$local_rc" ]; then
    note "~/.zshrc.local exists"
  elif is_dry_run; then
    note "would create ~/.zshrc.local (mode 600) for secrets"
  else
    (umask 077 && printf '%s\n' \
      '# Machine-specific settings and secrets. Not in any repo.' \
      '# Prefer reading tokens from 1Password, for example:' \
      '#   export SOME_TOKEN="$(op read op://Vault/Item/field)"' \
      > "$local_rc")
    note "created ~/.zshrc.local"
  fi

  if [ -n "$ZSHRC_BACKUP" ]; then
    warn "Your old ~/.zshrc was moved to $ZSHRC_BACKUP."
    warn "Move tokens and machine-specific lines from it into ~/.zshrc.local, then delete the backup."
  fi
}

# --- Git -----------------------------------------------------------------------
step_git() {
  log "Git"
  if [ "$(git config --global init.defaultBranch || true)" = main ]; then
    note "init.defaultBranch already main"
  else
    run git config --global init.defaultBranch main
  fi
  if git config --global filter.lfs.process >/dev/null 2>&1; then
    note "Git LFS already set up"
  elif command -v git-lfs >/dev/null 2>&1 || is_dry_run; then
    run git lfs install
  fi
  if ! git config --global user.email >/dev/null 2>&1; then
    warn "Git has no user.name/user.email yet; see manual-steps.md."
  fi
}

# --- Language toolchains ---------------------------------------------------------
step_toolchains() {
  log "Node (nvm $NVM_VERSION + latest LTS)"
  if [ -s "$HOME/.nvm/nvm.sh" ]; then
    note "nvm installed"
  else
    # PROFILE=/dev/null: the repo's zshrc already loads nvm.
    run /bin/bash -c "curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh | PROFILE=/dev/null bash"
  fi
  run /bin/bash -c '. "$HOME/.nvm/nvm.sh" && nvm install --lts && nvm alias default "lts/*"'

  log "Rust (rustup, stable)"
  if [ -x "$HOME/.cargo/bin/rustup" ]; then
    note "rustup installed"
    run "$HOME/.cargo/bin/rustup" toolchain install stable --profile default
  else
    # --no-modify-path: the repo's zshrc already sources ~/.cargo/env.
    run /bin/bash -c "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path --default-toolchain stable"
  fi

  log "Python $PYTHON_VERSION (uv)"
  if command -v uv >/dev/null 2>&1; then
    run uv python install "$PYTHON_VERSION"
  else
    note "would run: uv python install $PYTHON_VERSION (after Homebrew installs uv)"
  fi
}

# --- Touch ID for sudo ------------------------------------------------------------
step_touch_id_sudo() {
  log "Touch ID for sudo"
  local file=/etc/pam.d/sudo_local template=/etc/pam.d/sudo_local.template
  if [ -f "$file" ] && grep -q '^auth.*pam_tid\.so' "$file"; then
    note "already enabled"
  elif [ -f "$file" ]; then
    warn "$file exists without pam_tid.so; leaving it alone."
  elif [ -f "$template" ]; then
    # sudo_local survives macOS updates, unlike edits to /etc/pam.d/sudo.
    run sudo /bin/sh -c "sed 's/^#auth/auth/' '$template' > '$file'"
  else
    warn "$template not found; skipping."
  fi
}

# --- macOS preferences and role ---------------------------------------------------
step_macos_defaults() {
  log "macOS preferences"
  "$SCRIPT_DIR/macos-defaults.sh"
}

step_role() {
  local script="$SCRIPT_DIR/roles/$ROLE.sh"
  if [ -f "$script" ]; then
    log "Role: $ROLE"
    "$script"
  fi
}

step_command_line_tools
step_homebrew
step_brew_bundle
step_shell
step_git
step_toolchains
step_touch_id_sudo
step_macos_defaults
step_role

log "Done. Remaining steps that can't be scripted: $SCRIPT_DIR/manual-steps.md"
