function fish_prompt --description 'Two-line prompt: directory and git on top, ❯ below'
    set -l last_status $status

    # Blank line between the previous command's output and the next prompt
    echo

    set_color cyan
    echo -n (prompt_pwd)
    set_color normal

    if command git rev-parse --is-inside-work-tree &>/dev/null
        set -l branch (command git symbolic-ref --short HEAD 2>/dev/null; or command git rev-parse --short HEAD 2>/dev/null)
        set_color magenta
        echo -n "  $branch"

        if test -n "$(command git status --porcelain --ignore-submodules=dirty 2>/dev/null)"
            set_color yellow
            echo -n " ✦"
        end

        # "behind<TAB>ahead" relative to the upstream; silent when there is none
        set -l counts (command git rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null | string split \t)
        if test (count $counts) -eq 2
            set_color cyan
            test $counts[2] -gt 0; and echo -n " ↑$counts[2]"
            test $counts[1] -gt 0; and echo -n " ↓$counts[1]"
        end
        set_color normal
    end

    echo
    if test $last_status -eq 0
        set_color green
    else
        set_color red
    end
    echo -n '❯ '
    set_color normal
end
