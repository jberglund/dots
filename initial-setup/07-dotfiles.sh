#!/usr/bin/env bash
# Links the dotfiles, enables the secret-scan hook, makes fish the login shell.
# Needs stow, gitleaks and fish (installed by step 2). Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -x /opt/homebrew/bin/brew ]]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi

echo "Enabling the versioned git hooks (gitleaks pre-commit)..."
git config core.hooksPath .githooks

echo "Linking dotfiles with Stow..."
./link.sh

FISH="$(command -v fish || true)"
if [[ -z "$FISH" ]]; then
  echo "fish not found. Run step 2 first, then re-run this step."
  exit 1
fi

if ! grep -qx "$FISH" /etc/shells; then
  echo "Registering $FISH in /etc/shells..."
  echo "$FISH" | sudo tee -a /etc/shells >/dev/null
fi

if [[ "$(dscl . -read "$HOME" UserShell | awk '{print $2}')" != "$FISH" ]]; then
  echo "Setting login shell to $FISH..."
  chsh -s "$FISH"
fi

if [[ ! -f "$HOME/.config/git/config.local" ]]; then
  cat <<'EOF'

Git identity is not set. Create ~/.config/git/config.local:
  [user]
      email = you@example.com
EOF
fi
