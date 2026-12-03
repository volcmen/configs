# Dotfiles repository instructions

These instructions apply to all agents working in this repository. The
[README](README.md) is the full reference for the manager's behaviour, backups,
and recovery.

## What this repository is

`home/` is the single canonical tree of user configuration for two hosts: macOS
and Arch Linux with Hyprland. Paths under it mirror `$HOME`
(`home/.config/fish/config.fish` → `~/.config/fish/config.fish`).
[`dotfiles.manifest`](dotfiles.manifest) lists every managed file, one row each:

```text
app|platforms|kind|path|validator|required|tested_version
```

`platforms` is `macos`, `arch`, or `macos,arch`. `kind` is always `file`.
`validator` must be one of the names in `valid_validator()` in
[`bin/dotfiles`](bin/dotfiles); use `plain` for files with no syntax to check.
`tested_version` is the last application version the file was reviewed
against, or `unverified`. The manifest must be LF-only with no control bytes.

[`bin/dotfiles`](bin/dotfiles) is a Bash 3.2-compatible manager that installs
absolute symlinks from `$HOME` into this checkout. It never runs a package
manager or reloads an application, service, or compositor.

## Commands

```bash
./bin/dotfiles detect                 # physical host: macos or arch
./bin/dotfiles check [--target arch]  # manifest, source safety, validators
./bin/dotfiles diff                   # MATCH / DRIFT / MISSING / LINKED per file
./bin/dotfiles install                # print the plan only
bash tests/dotfiles-test.sh           # full suite
bash tests/dotfiles-test.sh test_name # one or more focused tests
```

`detect`, `check`, `diff`, and plain `install` are read-only.

## Safety rules

- Do not run `./bin/dotfiles install --apply` against the real `$HOME` unless
  the user asks for it in this task. It replaces live files with symlinks, and
  the backup set is the only way back.
- To test an install end to end, point it at a throwaway home in the scratch
  directory instead:
  `HOME=$tmp XDG_STATE_HOME=$tmp/.local/state XDG_CONFIG_HOME=$tmp/.config ./bin/dotfiles install --apply`.
- `--target` and `DOTFILES_TARGET` change validation only. They never allow an
  install on a different platform.
- Never commit secrets: age keys, `~/.config/sops`, tokens, or host-local state.
- `~/.claude` is tracked through an allowlist in [`.gitignore`](.gitignore):
  only `settings.json`, `keybindings.json`, and `statusline.py`.
  `.credentials.json`, `history.jsonl`, `projects/`, `sessions/`, caches, and
  plugin data stay out. Before adding another Claude file, read it in full,
  confirm it holds no tokens, MCP credentials, or conversation content, and
  add an explicit `!` exception for it.

## Syncing edits made on a host

Hosts that have not run `install --apply` hold real files, not symlinks, so
`diff` mixes two directions: repository changes the host has not adopted, and
host edits the repository has not taken. Before copying anything, separate them
by comparing each live file's mtime with the `git log` date of the tracked
file.

- Take a host edit verbatim. Change it only where the other platform would
  break, and name each such change to the user (for example `wl-copy` →
  `dotfiles-copy`).
- Do not merge in older repository additions the host no longer has (extra
  keybindings, aliases, options) without asking. A silent merge on 2026-12-02
  put macOS-only Zellij bindings back into the host's config.
- A file the host moved or split is not deleted. Look for it in autoloaded
  locations such as `~/.config/fish/functions/`.
- Check for referenced assets that are not tracked yet (images, scripts) and add
  them to both `home/` and the manifest.
- Afterwards, `./bin/dotfiles diff` should show `MATCH` for every synced file,
  except for the cross-platform changes you named.

## Cross-platform conventions

- Clipboard: call [`dotfiles-copy`](home/.local/bin/dotfiles-copy), which uses
  `pbcopy` or `wl-copy`, whichever is installed. Do not hard-code either in
  shared files. Zellij sets no `copy_command` and copies through OSC 52, which
  kitty accepts on both platforms. Yazi uses its own `for = "linux"` /
  `for = "macos"` keymap selectors.
- Session environment: on Arch, `~/.config/uwsm/env` sets `PATH`, `EDITOR`, and
  `BUN_INSTALL` for the whole Hyprland session. macOS has no uwsm, so
  [`conf.d/00-macos-env.fish`](home/.config/fish/conf.d/00-macos-env.fish) sets
  the same there (Homebrew, `~/.local/bin`, sops). Change both together.
- Fish: guard optional tools with `command -q`, in `config.fish` and in the
  wrapper functions (`ls`, `tree`, `ll`, `cat` fall back to the plain command).
- Kitty: shared settings go in `kitty.conf`; macOS-only ones (font size,
  `shell fish`, `macos_option_as_alt`) go in
  [`kitty/macos.conf`](home/.config/kitty/macos.conf), which the last line of
  `kitty.conf` loads with `globinclude ${KITTY_OS}.conf`. Linux has no
  override file.
- Keep Arch-only files (Hyprland, Waybar, Mako, UWSM, Fuzzel, portals) marked
  `arch` in the manifest.
- Yazi plugins are pinned in `home/.config/yazi/package.toml` and installed with
  `ya pkg install`. Do not vendor plugin code.

## Adding or changing a managed file

1. Put the file under `home/` at its `$HOME`-relative path.
2. Add or update its manifest row with the narrowest platforms and an allowed
   validator.
3. If the change sets intended behaviour, update or add an assertion in
   [`tests/dotfiles-test.sh`](tests/dotfiles-test.sh). For example,
   `test_shared_terminal_behavior_is_canonical` asserts the shared Kitty and
   Zellij settings, so it must change when those do.
4. Run `./bin/dotfiles check`, `./bin/dotfiles diff`, and the full suite.

## Interpreting results

- `RUNTIME UNVERIFIED` is non-blocking: the application's validator is not
  installed, or the file can only be proven inside a real session.
- `BLOCKED hyprland live-session` comes from `hyprctl configerrors` in the
  running compositor, not from the files in this repository. Check its real
  output with `hyprctl configerrors | od -c`: the manager treats any output as a
  diagnostic, even whitespace only.
- Some tests fail on hosts whose `stat`/`mv` behaviour differs from the
  fixtures. Judge a change by comparing its per-test results with an untouched
  tree (`git stash -u`, run, `git stash pop`), not by the summary line alone.

## Documentation and commits

- [`docs/compatibility/2026-08-30-platform-audit.md`](docs/compatibility/2026-08-30-platform-audit.md)
  is a dated record. Add a dated section for a decision that supersedes it
  instead of rewriting earlier entries; its documentation test greps for
  specific evidence strings.
- Use Conventional Commit subjects (`feat:`, `fix:`, `docs:`, `test:`). In the
  body, list the files changed and the checks run with their results. Work on
  `main`.
