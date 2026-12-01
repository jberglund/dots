#!/usr/bin/env bash
# Removes Apple apps you probably don't need. You pick which ones.
# All are free and can be reinstalled from the App Store.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
source ./lib.sh

APPS=(
  "GarageBand"
  "iMovie"
  "Keynote"
  "Pages"
  "Numbers"
)

installed=()
for app in "${APPS[@]}"; do
  if [[ -d "/Applications/${app}.app" ]]; then installed+=("$app"); else ui_info "skip: $app (not installed)"; fi
done

if (( ${#installed[@]} )); then
  chosen=$(ui_choose_many "Remove which apps? (space to toggle, enter to confirm)" "" "${installed[@]}")
  if [[ -n "$chosen" ]] && ui_confirm "Remove: $(printf '%s' "$chosen" | paste -sd, - | sed 's/,/, /g')?"; then
    while IFS= read -r app; do
      [[ -n "$app" ]] || continue
      sudo rm -rf "/Applications/${app}.app" && ui_info "removed: $app"
    done <<<"$chosen"
  fi
fi

ui_info "Built-in apps like Safari, Mail, Music live on the sealed system volume and can't be removed."
