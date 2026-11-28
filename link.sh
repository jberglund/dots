#!/bin/sh
# Symlink packages into $HOME with GNU Stow (options come from .stowrc).
#   ./link.sh            -> link every package
#   ./link.sh fish zed   -> link only these
set -eu

cd "$(dirname -- "$0")"

if ! command -v stow >/dev/null 2>&1; then
    printf '%s\n' 'GNU Stow is required. Install it with: brew install stow' >&2
    exit 1
fi

if [ "$#" -eq 0 ]; then
    set -- fish gh git rex zed
fi

stow --restow "$@"
