#!/usr/bin/env bash
# Links the dotfiles, enables the secret-scan hook, makes fish the login shell.
# Needs stow, gitleaks and fish (installed by step 2). Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"
source ./lib.sh
cd ..

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  ui_info "Enabling the versioned git hooks (gitleaks pre-commit)..."
  git config core.hooksPath .githooks
else
  ui_warn "Not a git clone (zip download?): skipping the pre-commit hook. Clone the repo to commit from this machine."
fi

ui_info "Linking dotfiles with Stow..."
./link.sh

FISH="$(command -v fish || true)"
if [[ -z "$FISH" ]]; then
  ui_warn "fish not found. Run step 2 first, then re-run this step."
  exit 1
fi

if ! grep -qx "$FISH" /etc/shells; then
  ui_info "Registering $FISH in /etc/shells..."
  echo "$FISH" | sudo tee -a /etc/shells >/dev/null
fi

if [[ "$(dscl . -read "$HOME" UserShell | awk '{print $2}')" != "$FISH" ]]; then
  ui_info "Setting login shell to $FISH..."
  chsh -s "$FISH"
fi

LOCAL_GIT="$HOME/.config/git/config.local"
if [[ ! -f "$LOCAL_GIT" ]]; then
  email=$(ui_input "Git email for this machine (empty to skip)" "you@example.com")
  if [[ -n "$email" ]]; then
    mkdir -p "$(dirname "$LOCAL_GIT")"
    printf '[user]\n\temail = %s\n' "$email" >"$LOCAL_GIT"
    ui_info "Wrote $LOCAL_GIT"
  else
    ui_warn "Git identity not set. Create $LOCAL_GIT with [user] email = you@example.com"
  fi
fi
