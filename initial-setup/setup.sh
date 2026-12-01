#!/usr/bin/env bash
# Runner. Pick the steps you want; they run in order.
#   ./setup.sh            -> checklist (gum if installed, plain prompt otherwise)
#   ./setup.sh 2 3        -> run steps 2 and 3
#   ./setup.sh all        -> run everything in order (asks before risky parts)
#   ./setup.sh --list     -> list steps and exit
set -euo pipefail
cd "$(dirname "$0")"
source ./lib.sh

STEPS=(
  "01-system.sh      updates + firewall (sudo)"
  "02-homebrew.sh    Homebrew + Brewfile apps/tools"
  "03-debloat.sh     remove Apple apps you don't need (you pick)"
  "04-defaults.sh    Finder, keyboard, trackpad, Dock, screenshots"
  "05-dock.sh        rebuild the Dock with only your apps"
  "06-homelab.sh     never sleep, auto-restart after power cut, SSH, hostname (sudo)"
  "07-dotfiles.sh    link dotfiles, enable gitleaks hook, fish as login shell"
)
# Ticked by default in the checklist.
DEFAULT_STEPS="2 3 4 5 7"

step() { printf '%s' "${STEPS[$(($1 - 1))]}"; }

if [[ "${1:-}" == "--list" || "${1:-}" == "-h" ]]; then
  for i in "${!STEPS[@]}"; do printf '  %d) %s\n' $((i + 1)) "${STEPS[$i]}"; done
  exit 0
fi

if [[ $# -eq 0 ]]; then
  selected=""
  for n in $DEFAULT_STEPS; do selected="${selected:+$selected,}$(step "$n")"; done
  chosen=$(ui_choose_many "Which steps should run? (space to toggle, enter to confirm)" \
    "$selected" "${STEPS[@]}") || exit 1
  # Each step starts with its script name (02-homebrew.sh): keep the number.
  set -- $(printf '%s\n' "$chosen" | sed -n 's/^0*\([0-9][0-9]*\)-.*/\1/p')
  [[ $# -gt 0 ]] || { ui_info "Nothing selected."; exit 0; }
  ui_confirm "Run steps $*?" || exit 0
elif [[ "$1" == "all" ]]; then
  set -- $(seq 1 ${#STEPS[@]})
fi

for n in "$@"; do
  if ! [[ "$n" =~ ^[0-9]+$ ]] || (( n < 1 || n > ${#STEPS[@]} )); then
    ui_warn "No step $n. Run ./setup.sh --list."; exit 1
  fi
done

failed=()
for n in "$@"; do
  script="${STEPS[$((n - 1))]%% *}"
  ui_header "Step $n: $(step "$n" | sed 's/^[^ ]* *//')"
  if ! bash "./$script"; then
    failed+=("$n")
    ui_warn "Step $n failed."
    ui_confirm "Continue with the remaining steps?" || break
  fi
  load_brew || true   # after step 2, later headers use gum
done

echo
if (( ${#failed[@]} )); then
  ui_warn "Done, but these steps failed: ${failed[*]}. Fix and re-run: ./setup.sh ${failed[*]}"
  exit 1
fi
ui_info "Done."
