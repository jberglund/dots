#!/usr/bin/env bash
# Removes Apple apps you probably don't need. Asks for each one.
# All are free and can be reinstalled from the App Store.
set -uo pipefail

APPS=(
  "GarageBand"
  "iMovie"
  "Keynote"
  "Pages"
  "Numbers"
)

for app in "${APPS[@]}"; do
  path="/Applications/${app}.app"
  [[ -d "$path" ]] || { echo "skip: $app (not installed)"; continue; }
  read -r -p "Remove $app? [y/N] " ans
  if [[ "$ans" =~ ^[Yy]$ ]]; then
    sudo rm -rf "$path" && echo "removed: $app"
  fi
done

echo "Note: built-in apps like Safari, Mail, Music live on the sealed system volume and can't be removed."
