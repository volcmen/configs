# Kitty windows open straight into zellij, and the window closes when zellij exits.
# Runs before config.fish, so this outer shell never sets up a prompt.
if status is-interactive; and set -q KITTY_PID; and not set -q ZELLIJ; and isatty stdin; and command -q zellij
    exec zellij
end
