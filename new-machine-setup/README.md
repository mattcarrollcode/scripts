# New machine setup

One script that sets up a Mac, or brings an existing one up to date. It's safe to run again: every
step checks first, and `--dry-run` shows what would change without changing anything.

```bash
git clone https://github.com/mattcarrollcode/scripts.git ~/dev/scripts
cd ~/dev/scripts/new-machine-setup
./bootstrap.sh --role mini --dry-run
./bootstrap.sh --role mini
```

Use `--role laptop` on the MacBook Pro. After it runs, work through
[manual-steps.md](manual-steps.md).

## What it does

1. Installs the Xcode Command Line Tools and Homebrew if they're missing.
2. Installs packages from [Brewfile](Brewfile), plus `Brewfile.<role>`
   ([mini](Brewfile.mini), [laptop](Brewfile.laptop)). Apps you already installed by hand are
   adopted, not reinstalled.
3. Links [zshrc](zshrc) to `~/.zshrc`. Any existing file is backed up first. It also creates an
   untracked `~/.zshrc.local` for secrets.
4. Sets Git's default branch to `main` and turns on Git LFS.
5. Installs nvm + the latest Node LTS, Rust stable (rustup), and Python 3.12 (uv).
6. Enables Touch ID for `sudo` via `/etc/pam.d/sudo_local`, which survives macOS updates.
7. Applies [macos-defaults.sh](macos-defaults.sh): Dock, Finder, typing and trackpad preferences.
8. Runs [roles/mini.sh](roles/mini.sh) on the Mini:
   - hostname `mini`
   - never sleep; wake on network; restart after power loss
   - Remote Login, with key-only SSH once a key is installed
   - automatic security updates, manual macOS updates
   - a hot corner that locks the screen

## Files

| File | Purpose |
|---|---|
| `bootstrap.sh` | Entry point. `--role mini\|laptop`, `--dry-run`. |
| `Brewfile`, `Brewfile.<role>` | Homebrew packages. Check them with `brew bundle check --verbose --file=Brewfile`. |
| `zshrc` | Shell config. Never put secrets here; use `~/.zshrc.local`. |
| `macos-defaults.sh`, `roles/*.sh` | Run on their own with `DRY_RUN=1` to preview. |
| `lib.sh` | Shared helpers (`run`, `log`, dry-run). |
| `manual-steps.md` | Sign-ins and privacy prompts that can't be scripted. |
