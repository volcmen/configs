# Dotfiles

One canonical `home/` tree for **macOS** and **Arch Linux with Hyprland**,
managed by `./bin/dotfiles`. The manager validates the files, shows how the
live home differs from the repository, and installs absolute symlinks into
this checkout. It never installs packages, changes the login shell, enables
services, or reloads applications or the compositor.

| Path | Purpose |
| --- | --- |
| `home/` | Managed files at their `$HOME`-relative paths. |
| `dotfiles.manifest` | One row per file: platforms, validator, reviewed version. |
| `bin/dotfiles` | The manager. Bash 3.2-compatible. |
| `tests/dotfiles-test.sh` | Test suite. |
| `docs/compatibility/` | Dated audit of platform decisions and evidence. |
| [`AGENTS.md`](AGENTS.md) | Contributor and agent workflow, including platform conventions. |

## Requirements

- Git and Bash 3.2 or newer.
- macOS, or Arch Linux with `ID=arch` in `/etc/os-release`.
- Optional: the applications themselves (Fish, Zellij, Starship, …). When one
  is installed, the manager runs its own validator against the file. When it is
  not, the file is reported as `RUNTIME UNVERIFIED`.

The manager does not need Homebrew, Python, Node, `jq`, GNU coreutils, or doti.

### What is managed

| Platform | Applications |
| --- | --- |
| macOS and Arch | Fish, Starship, Kitty, Zellij, Yazi, Git, Fontconfig, mpv, Claude Code (settings, keybindings, status line), the `dotfiles-copy` clipboard helper |
| Arch only | Hyprland (Lua), hypridle, hyprlock, hyprpaper, hyprsunset, Waybar, Mako, Fuzzel, UWSM, xdg-desktop-portal, `mimeapps.list`, Chromium flags |

Platform differences live in a few small, explicit places:

- `kitty/macos.conf`, which kitty loads only on macOS;
- `fish/conf.d/00-macos-env.fish`, which replaces the UWSM session environment
  on macOS;
- Yazi `for = "linux" | "macos"` keymaps.

See [AGENTS.md](AGENTS.md#platform-conventions).

## Quick start

```bash
git clone https://github.com/volcmen/configs.git "$HOME/.dotfiles"
cd "$HOME/.dotfiles"

./bin/dotfiles detect                     # read-only
./bin/dotfiles check                      # read-only
./bin/dotfiles diff                       # read-only
./bin/dotfiles install                    # read-only: prints the plan
./bin/dotfiles install --apply --backup   # applies it

ya pkg install                            # fetch the pinned Yazi plugins
```

Only `install --apply` writes to `$HOME`.

## Detect and check

```bash
./bin/dotfiles detect                 # macos | arch; anything else is rejected
./bin/dotfiles check                  # validate for this host
./bin/dotfiles check --target arch    # static validation for the other platform
```

`check` validates the manifest, source safety, syntax, and every native
validator that is available. For each file it prints a version row first:

```text
VERSION <app> <path> reviewed=<manifest> installed=<observed|unavailable|not-applicable>
```

Installed versions come from a fixed allowlist of version commands, never from
a package manager.

| Label | Meaning |
| --- | --- |
| `PASS` | Validation ran on the physical host. |
| `STATIC PASS` | Syntax or structure passed for another platform. |
| `RUNTIME UNVERIFIED` | Still needs the application binary or a real session. Non-blocking. |
| `SKIPPED` | An optional source (`required=no`) is absent. |
| `BLOCKED` | An unsafe source or a validation failure. Must be fixed. |

`--target` and `DOTFILES_TARGET=macos|arch` affect validation only. They never
allow an install on another platform.

## Preview and install

`diff` reports the state of each live path. It exits nonzero when anything
differs, which is normal:

| State | Meaning |
| --- | --- |
| `MATCH` | Regular file, identical to the repository copy. |
| `DRIFT` | Regular file with different content. |
| `MISSING` | Nothing at the path. |
| `LINKED` | Already the symlink `install --apply` creates. |
| `FOREIGN_LINK` | A symlink to somewhere else. |
| `TYPE_CONFLICT` | A directory or a special file. |
| `SKIPPED` | An optional source (`required=no`) is absent. |

Plain `install` prints a plan of `CREATE`, `NOOP`, `CONFLICT`, `BACKUP`,
`SKIPPED`, and `BLOCKED` actions. Before writing anything, it runs every file's
validator; any failure blocks both preview and apply.

`install --apply --backup` moves conflicting regular files and foreign
symlinks into a backup set, then creates the links:

- Without `--backup`, it links only missing targets and refuses to replace
  anything that exists.
- Directory and type conflicts always block.
- Backups are moves, not copies, so each target's parent directory must be on
  the same filesystem as the backup directory. A plan that crosses filesystems
  is rejected before anything changes.

## Backups and recovery

Each apply that moves files creates one backup set:

```text
${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups/<UTC timestamp>-<pid>/
├── files/               # moved originals, at $HOME-relative paths
├── report.tsv           # append-only transaction log
└── report-recovery.tsv  # hardlink to the same log; survives if report.tsv is removed
```

Report rows:

| Row | Records |
| --- | --- |
| `MOVE_INTENT` | A planned move. It is written before the move happens. |
| `MOVE_FINAL` | Where the moved file actually ended up. The last complete row for an intent wins. |
| `LINK` | The relative path, the source in this checkout, and the installed target. |
| `UNOWNED_DISPLACED` | An unexpected file the installer could not safely return. It is never deleted. |
| `REPORT_RECOVERY` | Where the recovery log is, after a failure. |

The transaction checks itself throughout:

- An install lock is held for the whole transaction.
- Every target and backup is identified by device and inode, and checked again
  before each change and at commit.
- If any check fails, the transaction rolls back what it changed. It restores
  files without overwriting and keeps anything unexpected, never deleting a
  file whose ownership it cannot prove.

To undo a completed install by hand:

1. Open `report.tsv`, or `report-recovery.tsv` if `report.tsv` is gone.
2. For each `MOVE_INTENT`, take its last `MOVE_FINAL` row. Check that the live
   target is still the symlink named in the matching `LINK` row. If it has
   changed since the install, stop.
3. Remove that symlink, then move `files/<path>` back to the original target.
4. Run `./bin/dotfiles diff` to confirm.

There is no restore subcommand. Keep each backup set together with its report.

## Updating versions

`tested_version` in the manifest is the version a file was last reviewed
against. It is not the latest release. To move a file to a newer application
version:

1. Upgrade the application with the host's own package tools.
2. Read the upstream changes, adjust the config, and run its native validator.
   For behaviour changes, update the matching test.
3. Set `tested_version` to the installed version that `check` reports, then run
   `./bin/dotfiles check` and `bash tests/dotfiles-test.sh`.

A `tested_version` is either `unverified` or a semver-style token, such as
`0.57.2` or `v1.2.3-rc.1+build.7`. Anything else is rejected.

Yazi plugins are pinned by revision and hash in
`home/.config/yazi/package.toml` and are never vendored or fetched by the
manager. Install them with `ya pkg install`. To update one, run
`ya pkg upgrade`, review the change, and commit the new pin.

## Arch/Hyprland runtime verification

macOS can only check Arch files statically. On the Arch machine, run the
read-only gate:

```bash
./bin/dotfiles check --target arch
./bin/dotfiles diff
./bin/dotfiles install
hyprctl configerrors
fuzzel --check-config --config="$PWD/home/.config/fuzzel/fuzzel.ini"
zellij --config "$PWD/home/.config/zellij/config.kdl" setup --check
```

Then check by hand the behaviour no validator covers:

- bindings, layout, theme, and window rules;
- startup units, idle, lock, and screen power;
- launcher and notifications;
- portals, terminal, and clipboard.

Anything not observed stays `RUNTIME UNVERIFIED`.

`hyprland live-session` reports `hyprctl configerrors` for the running session
only. A clean result does not prove that the repository's Lua files are the
ones loaded. Any output blocks the check, even whitespace, so inspect it with
`hyprctl configerrors | od -c`.

## Using doti

[doti](https://github.com/volcmen/doti) can manage the same `home/` tree as its
home mirror. Use either doti or `./bin/dotfiles` for a given target, never both.
