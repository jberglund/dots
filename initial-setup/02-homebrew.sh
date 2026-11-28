#!/usr/bin/env bash
# Installs Homebrew, then everything in ./Brewfile.
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make brew available now and in future shells (Apple Silicon vs Intel path)
if [[ -x /opt/homebrew/bin/brew ]]; then BREW=/opt/homebrew/bin/brew; else BREW=/usr/local/bin/brew; fi
eval "$("$BREW" shellenv)"
grep -qs 'brew shellenv' ~/.zprofile || echo "eval \"\$($BREW shellenv)\"" >> ~/.zprofile

brew analytics off
brew bundle --file=./Brewfile
brew cleanup
