# Dotfiles

Curated user configuration managed with GNU Stow. The repository contains only explicitly allowlisted files; credentials, history, caches, sessions, and application-generated state stay outside it.

## Packages

Each top-level directory (except `initial-setup`) is a Stow package. Inside a package, files sit at their path relative to `$HOME`, so `zed/.config/zed/settings.json` is linked to `~/.config/zed/settings.json`. Stow options live in `.stowrc` (target `~`, no folding, so app-generated files never land in the repo).

| Package   | Managed files                                                               |
| --------- | --------------------------------------------------------------------------- |
| `fish`    | Main config, prompt, and tool initialization                                |
| `gh`      | GitHub CLI preferences only; authentication stays in `gh/hosts.yml` locally |
| `git`     | Global config and ignore rules; email lives in local `config.local`         |
| `rex`     | Rex keybindings                                                             |
| `zed`     | Settings, keymap, and tasks; no API keys                                    |

## Install

Install GNU Stow and Gitleaks, and enable the versioned pre-commit hook:

```sh
brew install stow gitleaks
git config core.hooksPath .githooks
```

From the repository root, link all managed files:

```sh
./link.sh
```

The script refuses to run without Stow. Stow won't overwrite files it doesn't own, so `link.sh` first moves any existing file at a managed path to `~/.dotfiles-backup/<timestamp>/` and prints what it moved.

To link or relink only selected packages:

```sh
./link.sh fish zed
```

To add a package, mirror the file's location under `$HOME`, allowlist it in `.gitignore`, and add the package name to `link.sh`:

```sh
mkdir -p nvim/.config && mv ~/.config/nvim nvim/.config/
./link.sh nvim
```

To remove a package's links: `stow -D <package>`. To preview without changing anything: `stow -nv <package>`.

## New machine

A new Mac has no git until the Xcode Command Line Tools are installed. Install them (a dialog opens; wait for it to finish), then clone and run the bootstrap:

```sh
xcode-select --install
git clone https://github.com/jberglund/dots.git ~/dots
~/dots/initial-setup/setup.sh
```

`initial-setup/` holds the macOS bootstrap scripts (not a Stow package). `setup.sh` lets you pick steps from a checklist, or you can pass step numbers (`setup.sh 2 7`, `setup.sh all`, `setup.sh --list`). Step 2 installs Homebrew, the Brewfile, and Bun (with Bun's own installer); step 7 enables the pre-commit hook, runs `./link.sh`, makes fish the login shell, and asks for your git email.

The prompts use [gum](https://github.com/charmbracelet/gum) when it is installed (the Brewfile includes it) and fall back to plain bash prompts on a fresh Mac, so the first run works before Homebrew exists. The shared prompt helpers live in `initial-setup/lib.sh`.

Git identity is per machine. Step 7 offers to write it; otherwise, after linking, create `~/.config/git/config.local`:

```ini
[user]
	email = you@example.com
```

## Moving the repository

Symlinks contain path information. After moving this directory, run `./link.sh` again from its new location to replace the links with correct ones.

## Local files and secrets

Authentication and application state remain outside the repository. In particular, never add:

- `~/.config/gh/hosts.yml`
- `~/.config/git/config.local`
- `~/.config/op/`
- `~/.config/opencode/service.json`
- shell history, Fish universal variables, or Zed conversation/database files
- API keys or tokens in Zed and other application settings

The root `.gitignore` denies files by default. Adding configuration requires an explicit allowlist entry and a review of the file for credentials or private information. Stage files explicitly with `git add <path>` and inspect `git diff --cached` before committing.

The pre-commit hook runs `gitleaks protect --staged --redact` and blocks commits if Gitleaks is missing. This is a safety net, not a replacement for reviewing staged changes.

If a secret is ever committed, rotate it and remove it from Git history; deleting it in a later commit is insufficient.
