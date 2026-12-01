#!/usr/bin/env bash
# Shared prompts for the setup steps. Uses gum when it is installed
# (step 2 installs it) and falls back to plain bash prompts otherwise,
# so a fresh Mac works before Homebrew exists.
# Written for macOS's bash 3.2: no mapfile, no associative arrays.

# Put Homebrew (and so gum) on PATH if it is installed. The runner calls
# this again after step 2 so later headers switch to gum.
load_brew() {
  command -v brew >/dev/null 2>&1 && return 0
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$b" ]]; then eval "$("$b" shellenv)"; return 0; fi
  done
  return 1
}
load_brew || true

has_gum() { command -v gum >/dev/null 2>&1 && [[ -t 0 ]]; }

# ui_header "Step 2: Homebrew"
ui_header() {
  if has_gum; then
    gum style --border rounded --padding "0 2" --margin "1 0 0 0" --bold --foreground 212 "$1"
  else
    printf '\n=== %s ===\n' "$1"
  fi
}

ui_info() { if has_gum; then gum log --level info "$*"; else printf '%s\n' "$*"; fi; }
ui_warn() { if has_gum; then gum log --level warn "$*"; else printf 'warning: %s\n' "$*" >&2; fi; }

# ui_confirm "Remove GarageBand?" && ...   (default: no)
ui_confirm() {
  if has_gum; then
    gum confirm --default=false "$1"
  else
    local ans
    read -r -p "$1 [y/N] " ans
    [[ "$ans" =~ ^[Yy]$ ]]
  fi
}

# name=$(ui_input "Hostname" "homelab")   -> prints the answer (may be empty)
ui_input() {
  local prompt=$1 placeholder=${2:-}
  if has_gum; then
    gum input --header "$prompt" --placeholder "$placeholder"
  else
    local ans
    read -r -p "$prompt${placeholder:+ (e.g. $placeholder)}: " ans
    printf '%s\n' "$ans"
  fi
}

# ui_choose_many "Header" "preselected,csv" item1 item2 ...
# Prints the chosen items, one per line. Preselected items are ticked by
# default; in the fallback, pressing Enter accepts them.
ui_choose_many() {
  local header=$1 selected=$2; shift 2
  if has_gum; then
    gum choose --no-limit --header "$header" --selected "$selected" "$@"
    return
  fi
  local i=1 item defaults="" mark
  printf '%s\n' "$header" >&2
  for item in "$@"; do
    mark=" "
    if [[ ",$selected," == *",$item,"* ]]; then mark="x"; defaults="$defaults $i"; fi
    printf '  [%s] %d) %s\n' "$mark" "$i" "$item" >&2
    i=$((i + 1))
  done
  local ans n
  read -r -p "Numbers separated by spaces, 'all', or Enter for [x]: " ans
  [[ -z "$ans" ]] && ans=$defaults
  if [[ "$ans" == "all" ]]; then ans=$(seq 1 $#); fi
  for n in $ans; do
    if ! [[ "$n" =~ ^[0-9]+$ ]] || (( n < 1 || n > $# )); then printf 'skip: %s\n' "$n" >&2; continue; fi
    printf '%s\n' "${!n}"
  done
}

# ui_spin "Installing..." cmd args...   -> spinner with gum; output kept in a
# log that is shown if the command fails.
ui_spin() {
  local title=$1; shift
  if ! has_gum; then
    printf '%s\n' "$title"
    "$@"
    return
  fi
  local log rc=0
  log=$(mktemp -t setup-spin)
  # shellcheck disable=SC2016  # expanded by the inner bash, not here
  gum spin --spinner dot --title "$title" -- bash -c '"$@" >"$0" 2>&1' "$log" "$@" || rc=$?
  if (( rc != 0 )); then
    ui_warn "Failed: $*  (log: $log)"
    tail -n 30 "$log" >&2
  else
    rm -f "$log"
  fi
  return "$rc"
}
