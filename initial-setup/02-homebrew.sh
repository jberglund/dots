#!/usr/bin/env bash
# Installs Homebrew, then everything in ./Brewfile, then Bun.
set -euo pipefail
cd "$(dirname "$0")"
source ./lib.sh

if ! command -v brew >/dev/null 2>&1; then
  # NONINTERACTIVE makes the installer use `sudo -n`, which fails unless
  # sudo is already unlocked. Ask for the password once up front.
  ui_info "Installing Homebrew (asks for your password)..."
  sudo -v
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make brew available now and in future shells (Apple Silicon vs Intel path)
if [[ -x /opt/homebrew/bin/brew ]]; then BREW=/opt/homebrew/bin/brew; else BREW=/usr/local/bin/brew; fi
eval "$("$BREW" shellenv)"
grep -qs 'brew shellenv' ~/.zprofile || echo "eval \"\$($BREW shellenv)\"" >> ~/.zprofile

brew analytics off
# Not behind a spinner: casks can ask for your password.
ui_info "Installing the Brewfile..."
brew bundle --file=./Brewfile
ui_spin "Cleaning up..." brew cleanup

# Bun from its own installer (it isn't in Homebrew's core repository).
# SHELL=/bin/sh stops it from appending to config.fish, which is a symlink
# into this repo and already puts ~/.bun/bin on PATH.
if [[ ! -x "$HOME/.bun/bin/bun" ]]; then
  ui_info "Installing Bun..."
  curl -fsSL https://bun.sh/install | SHELL=/bin/sh bash >/dev/null
else
  ui_info "Bun already installed (update with: bun upgrade)"
fi
