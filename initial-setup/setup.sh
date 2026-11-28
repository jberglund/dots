#!/usr/bin/env bash
# Runner. Pick the steps you want, in any order, one at a time.
#   ./setup.sh            -> list steps
#   ./setup.sh 2 3        -> run steps 2 and 3
#   ./setup.sh all        -> run everything in order (asks before risky parts)
set -euo pipefail
cd "$(dirname "$0")"

STEPS=(
  "01-system.sh      updates + firewall"
  "02-homebrew.sh    Homebrew + Brewfile apps/tools"
  "03-debloat.sh     remove Apple apps you don't need (asks per app)"
  "04-defaults.sh    Finder, keyboard, trackpad, Dock, screenshots"
  "05-dock.sh        rebuild the Dock with only your apps"
  "06-homelab.sh     never sleep, auto-restart after power cut, SSH, hostname"
  "07-dotfiles.sh    link dotfiles, enable gitleaks hook, fish as login shell"
)

if [[ $# -eq 0 ]]; then
  echo "Steps:"
  for i in "${!STEPS[@]}"; do printf "  %d) %s\n" "$((i+1))" "${STEPS[$i]}"; done
  echo; echo "Run: ./setup.sh <numbers...> | all"
  exit 0
fi

if [[ "$1" == "all" ]]; then set -- 1 2 3 4 5 6 7; fi

for n in "$@"; do
  idx=$((n-1))
  script="${STEPS[$idx]%% *}"
  echo; echo "=== Step $n: ${STEPS[$idx]} ==="
  bash "./$script"
done
echo; echo "Done."
