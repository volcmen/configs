# Keep managed user tools ahead of system fallbacks without duplicating PATH
# entries in nested fish sessions (for example, kitty -> zellij -> fish).
set --export BUN_INSTALL "$HOME/.bun"
fish_add_path --path --move --prepend \
    "$HOME/.local/bin" \
    "$BUN_INSTALL/bin" \
    "$HOME/.opencode/bin" \
    "$HOME/.lmstudio/bin"

if test -d /opt/homebrew/bin
    fish_add_path --path --move --prepend /opt/homebrew/bin
end

if test -d "$HOME/.local/share/sbg/shims"
    fish_add_path --path --move --prepend "$HOME/.local/share/sbg/shims"
end

if status is-interactive
    if command -q starship
        # Starship + transient prompt: once a command is submitted, its prompt
        # collapses to `❯ cmd` with the run time on the right (fish ≥ 4.1 native).
        function starship_transient_prompt_func
            starship module character $argv
        end
        function starship_transient_rprompt_func
            set_color 565f89
            date +%T
            set_color normal
        end
        starship init fish | source
        enable_transience
    end

    if command -q zoxide
        zoxide init fish | source
    end

    # Only auto-start zellij inside kitty sessions.
    if set -q KITTY_PID; and command -q zellij
        set -g ZELLIJ_AUTO_EXIT true
        eval (zellij setup --generate-auto-start fish | string collect)
    end

    # Modern replacements.
    if command -q eza
        alias ls "eza --icons"
        alias tree "eza --tree --icons"
    end

    if command -q bat
        alias cat "bat --plain"
    end

    if command -q zoxide
        alias cd z
    end

    if command -q fd
        alias find fd
    end

    # Shorthands.
    if command -q nvim
        alias nv nvim
    end

    if command -q lazygit
        alias lg lazygit
    end

    alias clauded "claude --dangerously-skip-permissions"
end

# No greeting.
set -g fish_greeting

# pacdiff: use nvim instead of vim
set -gx DIFFPROG "nvim -d"

set -gx SOPS_AGE_KEY_FILE $HOME/.config/sops/age/keys.txt
