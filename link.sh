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

# Stow refuses to replace files it doesn't own (for example a settings.json
# an app wrote on first launch). Move those aside first so linking succeeds.
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
for pkg in "$@"; do
    [ -d "$pkg" ] || continue
    find "$pkg" \( -type f -o -type l \) ! -name .DS_Store | while IFS= read -r src; do
        target="$HOME/${src#"$pkg"/}"
        # Already linked to this repo: nothing to do.
        [ "$target" -ef "$src" ] && continue
        if [ -e "$target" ] || [ -L "$target" ]; then
            [ -d "$target" ] && [ ! -L "$target" ] && continue
            mkdir -p "$(dirname -- "$backup/${src#"$pkg"/}")"
            mv -- "$target" "$backup/${src#"$pkg"/}"
            printf 'Backed up %s to %s\n' "$target" "$backup/${src#"$pkg"/}"
        fi
    done
done

stow --restow "$@"
