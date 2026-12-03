# macOS session environment. On Arch, ~/.config/uwsm/env sets PATH, EDITOR and
# BUN_INSTALL for the whole Hyprland session; macOS has no uwsm, so fish sets
# them here, for login and non-interactive shells too. Other systems return.
test (uname) = Darwin; or return

set -gx BUN_INSTALL $HOME/.bun
# sops looks in ~/Library/Application Support on macOS; keep the XDG path.
set -gx SOPS_AGE_KEY_FILE $HOME/.config/sops/age/keys.txt

# Each call puts its directories first, so the last call wins: sbg shims, then
# Homebrew, then user bins. fish_add_path skips directories that do not exist,
# and --move keeps nested shells (kitty -> zellij -> fish) free of duplicates.
fish_add_path --path --move --prepend $HOME/.local/bin $BUN_INSTALL/bin $HOME/.opencode/bin $HOME/.lmstudio/bin
fish_add_path --path --move --prepend /opt/homebrew/bin
fish_add_path --path --move --prepend $HOME/.local/share/sbg/shims

command -q nvim; and set -gx EDITOR nvim
