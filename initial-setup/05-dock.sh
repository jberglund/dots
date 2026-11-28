#!/usr/bin/env bash
# Empties the Dock, then adds only the apps listed below.
# Needs dockutil (installed by step 2). Edit the list to taste.
set -uo pipefail

command -v dockutil >/dev/null || { echo "dockutil missing. Run step 2 first."; exit 1; }

APPS=(
  "/System/Applications/Utilities/Terminal.app"
  "/Applications/Safari.app"
  "/Applications/OrbStack.app"
  "/System/Applications/System Settings.app"
)

dockutil --remove all --no-restart
for a in "${APPS[@]}"; do
  [[ -d "$a" ]] && dockutil --add "$a" --no-restart || echo "skip: $a"
done
killall Dock
