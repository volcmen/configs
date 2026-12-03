# fish ≥ 4.9. zellij: conf.d/05-zellij.fish · abbreviations: conf.d/abbr.fish
# Session env (PATH, EDITOR, BUN_INSTALL…) is set once in ~/.config/uwsm/env and inherited.
# macOS has no uwsm session: conf.d/00-macos-env.fish sets the same there.
# Profile startup: fish --profile-startup /tmp/fish.prof -ic exit

set -g fish_greeting

status is-interactive; or return

# ── Pagers ───────────────────────────────────────────────────────────────────
set -gx DIFFPROG 'nvim -d' # pacdiff (default: vim -d)
set -gx LESS -RFi # colours, quit if one screen, smart-case search
set -gx MANPAGER 'nvim +Man!' # needs man-db: `paru -S man-db`

# ── fzf ──────────────────────────────────────────────────────────────────────
# Without these, ctrl-t/alt-c use fzf's walker, which ignores .gitignore.
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git'
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
# Tokyo Night colours, from folke/tokyonight.nvim extras/fzf.
set -gx FZF_DEFAULT_OPTS "\
--style=full --layout=reverse --info=inline-right --highlight-line --bind=ctrl-/:toggle-preview \
--color=bg+:#283457,bg:#16161e,gutter:#16161e,fg:#c0caf5,query:#c0caf5:regular \
--color=hl:#2ac3de,hl+:#2ac3de,border:#27a1b9,scrollbar:#27a1b9,label:#7aa2f7 \
--color=header:#ff9e64,separator:#ff9e64,info:#545c7e,prompt:#2ac3de \
--color=pointer:#ff007c,marker:#ff007c,spinner:#ff007c"
set -gx FZF_CTRL_T_OPTS "--preview 'bat --color=always --style=numbers --line-range=:500 {}'"
set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always --icons=always {}'"

# Since 4.3 colours are globals chosen here, not universals in fish_variables.
# The theme picks its Night or Day section from the terminal background.
fish_config theme choose tokyonight

# Starship, with fish's native transient prompt (4.1+): once a command is submitted, its prompt
# collapses to `❯ cmd`, with the time it was run on the right.
if command -q starship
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

# Each tool is optional, so a machine without one (a fresh Mac) still starts cleanly.
command -q mise; and mise activate fish | source
command -q fzf; and fzf --fish | source # ctrl-t files · alt-c cd · ctrl-r history · shift-tab fuzzy complete
command -q zoxide; and zoxide init fish --cmd cd | source # keep last (zoxide docs)
