# Homebrew first, so everything below can find brew-installed tools
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv fish | source
end

if status is-interactive
    # No "Welcome to fish" banner on startup
    set -g fish_greeting

    if type -q zoxide
        zoxide init fish | source
    end

    # Completion pager
    set -g fish_pager_color_prefix cyan --bold --underline
    set -g fish_pager_color_completion normal
    set -g fish_pager_color_description yellow
    set -g fish_pager_color_progress brwhite --background=brblack

    set -g fish_pager_color_selected_background --background=brblack
    set -g fish_pager_color_selected_prefix brcyan --bold --underline
    set -g fish_pager_color_selected_completion brwhite --bold
    set -g fish_pager_color_selected_description yellow --italics
end

set -gx EDITOR zed
set -gx VISUAL zed

set --export BUN_INSTALL "$HOME/.bun"
fish_add_path --global "$BUN_INSTALL/bin"
fish_add_path --global "$HOME/.local/bin"

# powershell
# fish_add_path $HOME/.dotnet/tools
