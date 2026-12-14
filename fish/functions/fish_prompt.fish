function fish_prompt
    # Gruvbox-inspired colors
    set -l yellow fabd2f
    set -l blue 83a598
    set -l green 8ec07c
    set -l purple d3869b
    set -l gray 928374

    # Username
    set_color $yellow
    echo -n $USER

    # Hostname
    set_color $gray
    echo -n "@"

    set_color $blue
    echo -n (prompt_hostname)

    # Directory
    set_color $gray
    echo -n " in "

    set_color $green
    echo -n (prompt_pwd)

    # Git branch (only inside a Git repository)
    set -l branch (git branch --show-current 2>/dev/null)

    if test -n "$branch"
        echo
        set_color $purple
        echo -n "git:("

        set_color $yellow
        echo -n $branch

        set_color $purple
        echo -n ")"
    end

    # Prompt symbol
    echo
    set_color $green
    echo -n "❯ "

    set_color normal
end
