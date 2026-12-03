# AGENTS.md

Instructions for coding agents working in this repository. They apply to the
whole tree. The [README](README.md) is the authoritative reference for the
manager's internals (validation labels, install transactions, backups, and
recovery). This file covers how to work here safely.

## Repository at a glance

One canonical configuration tree serves two hosts: **macOS** and **Arch Linux
with Hyprland**. Everything under `home/` mirrors `$HOME`, so
`home/.config/fish/config.fish` installs as `~/.config/fish/config.fish`.

| Path | Role |
| --- | --- |
| [`home/`](home/) | The managed files, at their `$HOME`-relative paths. |
| [`dotfiles.manifest`](dotfiles.manifest) | One row per managed file: platforms, validator, reviewed version. A file under `home/` without a row is never installed. |
| [`bin/dotfiles`](bin/dotfiles) | Bash 3.2-compatible manager. It validates sources and installs absolute symlinks into this checkout. It never runs a package manager, changes the login shell, enables a service, or reloads an application or the compositor. |
| [`tests/dotfiles-test.sh`](tests/dotfiles-test.sh) | Self-contained test suite: manager behaviour plus content assertions for shared configs. |
| [`docs/compatibility/`](docs/compatibility/) | Dated audit record of platform decisions and verification evidence. |
| [`docs/superpowers/`](docs/superpowers/) | The original design spec and implementation plan. Historical; do not update. |
| [`.gitignore`](.gitignore) | Includes the `~/.claude` allowlist (see [Secrets](#secrets)). |

### Manifest format

```text
app|platforms|kind|path|validator|required|tested_version
```

| Field | Values |
| --- | --- |
| `app` | Grouping label, for example `fish` or `hyprland`. |
| `platforms` | `macos`, `arch`, or `macos,arch`. Use the narrowest set that is correct. |
| `kind` | Always `file`. |
| `path` | `$HOME`-relative path, no whitespace. It must exist under `home/`. |
| `validator` | A name accepted by `valid_validator()` in `bin/dotfiles`: `plain`, `shell`, `fish`, `fontconfig`, `fuzzel`, `git`, `hyprconf`, `hyprland-lua`, `ini`, `jsonc`, `kitty`, `lua`, `mako`, `mpv`, `python`, `starship`, `toml`, `uwsm-shell`, `xml`, `zellij`, `css`. Use `plain` for files with no syntax to check (images, licences, themes). |
| `required` | `yes` or `no`. A missing `yes` source blocks. |
| `tested_version` | The application version the file was last reviewed against, or `unverified`. It is informational only: set it to the installed version reported by `check` once you have actually validated the file with that version. |

The manifest must be LF-only, with no other control bytes.

## Commands

```bash
./bin/dotfiles detect                          # physical host: macos | arch
./bin/dotfiles check                           # manifest, source safety, native validators
./bin/dotfiles check --target macos            # static validation for the other platform
./bin/dotfiles diff                            # per-file state of the live home
./bin/dotfiles install                         # print the install plan; writes nothing
bash tests/dotfiles-test.sh                    # full suite (a few minutes)
bash tests/dotfiles-test.sh test_a test_b      # focused tests, by function name
```

`detect`, `check`, `diff`, and plain `install` are read-only. `diff` exits
nonzero on ordinary drift; that is not an error. For a platform other than the
physical host, `diff --target` also needs `--staging-home DIR`.

`diff` states:

| State | Meaning |
| --- | --- |
| `MATCH` | Live file is a regular file, byte-identical to the repository. |
| `DRIFT` | Live file is a regular file with different content. |
| `MISSING` | Nothing at the live path. |
| `LINKED` | Live path is the symlink `install --apply` creates. |
| `FOREIGN_LINK` | Live path is a symlink to somewhere else. |
| `TYPE_CONFLICT` | Live path is a directory or a special file. |
| `SKIPPED` | Optional source (`required=no`) is absent. |

## Hard rules

1. **Never modify the user's live configuration.** Read from `$HOME`; write only
   to this checkout and the session scratch directory. This applies to syncing,
   testing, and verification alike.
2. **Never run `./bin/dotfiles install --apply` against the real `$HOME`** unless
   the user asks for it in the current task. It replaces live files with
   symlinks, and its backup set is the only way back. To exercise an install end
   to end, use a throwaway home:

   ```bash
   tmp=$(mktemp -d -p "$SCRATCH")   # SCRATCH = the session scratch directory
   HOME=$tmp XDG_STATE_HOME=$tmp/.local/state XDG_CONFIG_HOME=$tmp/.config \
     ./bin/dotfiles install --apply
   ```

3. `--target` and `DOTFILES_TARGET` affect validation only. They never permit an
   install on another platform.
4. Do not install packages, reload services or the compositor, change the login
   shell, or run `ya pkg` on the user's behalf.
5. Commit and push only when the user asks. Work on `main`; never force-push or
   rewrite published history. If a push is rejected, fetch and inspect the
   incoming commits before rebasing. Keep edits the user made on GitHub unless
   they say otherwise.

### Secrets

- Never commit age keys, anything under `~/.config/sops`, tokens, credentials,
  shell history, or host-local state.
- `~/.claude` is tracked through an allowlist in `.gitignore`: only
  `settings.json`, `keybindings.json`, and `statusline.py`. Before you allow
  another file, read it in full, confirm it holds no tokens, MCP credentials,
  or conversation content, and add an explicit `!/home/.claude/<file>`
  exception.
- Before every commit, scan the staged diff:

  ```bash
  git diff --cached | grep '^+' | grep -inE 'token|secret|passw|api[_-]?key|BEGIN .*PRIVATE|AGE-SECRET|bearer|ghp_'
  ```

  Then judge each hit. Field names, such as `total_input_tokens` or
  syntax-theme scopes like `token.info-token`, are not secrets.

## Syncing edits made on a host

Hosts that have not run `install --apply` hold real files, not symlinks, so
`diff` mixes two directions:

- **host edits** the repository has not taken yet;
- **repository changes** the host never adopted.

Only the first kind is a sync. Work through these steps in order.

1. **Classify each drifted file by which side changed last.** Compare the live
   file's mtime with the date of the last commit that touched its repository
   copy. On macOS, replace `stat -c %Y` with `stat -f %m` and `*arch*` with
   `*macos*`.

   ```bash
   grep -v '^#' dotfiles.manifest | while IFS='|' read -r _ plat _ path _; do
     case $plat in *arch*) ;; *) continue ;; esac
     live=$HOME/$path repo=home/$path
     [ -e "$live" ] || { echo "MISSING     $path"; continue; }
     cmp -s "$live" "$repo" && continue
     if [ "$(stat -c %Y "$live")" -gt "$(git log -1 --format=%ct -- "$repo")" ]
     then echo "HOST-NEWER  $path"; else echo "REPO-NEWER  $path"; fi
   done
   ```

2. **Find new host files that are not tracked yet.** Look under each managed
   application directory. Skip `*.bak*` files, `fish_variables`, and Yazi
   `plugins/` (installed by `ya pkg`).

   ```bash
   fd -H -t f --changed-within 2d . ~/.config/<app> |
     while read -r f; do grep -qF "|${f#"$HOME"/}|" dotfiles.manifest || echo "UNTRACKED $f"; done
   ```

   Also check files that the new configs reference, such as images, scripts,
   themes, and Yazi flavors.
3. **Account for deletions.** A tracked file that is `MISSING` on the host, but
   was present at the last sync, was usually moved or split. Find its
   replacement before you remove it. Check `require(...)` targets in Hyprland
   Lua, and fish autoload directories (`conf.d/`, `functions/`). Remove a
   genuinely deleted file from both `home/` and the manifest.
4. **Read every diff before copying.** Take host edits verbatim. Change them only
   where the other platform would break, and tell the user about each such
   change. See [Platform conventions](#platform-conventions).
5. **Do not merge older repository additions back in.** Extra keybindings,
   aliases, or options that the host no longer has stay out unless the user
   asks. On 2026-12-02, a silent merge restored Zellij bindings the user had
   removed. The exception is macOS-only parts the host cannot have; preserve
   those through the platform mechanisms below.
6. **Leave out what is not configuration:**
   - symlinks in `~/.local/bin` that point at installed programs. They are
     binaries, so never `cat` them;
   - systemd `*.wants/` enablement links;
   - backups, caches, and generated state.
7. **Finish with the verification below.** Afterwards, `diff` on the host should
   show `MATCH` for every synced file, except for the platform adaptations you
   reported.

## Platform conventions

| Concern | Arch | macOS | Where |
| --- | --- | --- | --- |
| Session environment (`PATH`, `EDITOR`, `BUN_INSTALL`) | `~/.config/uwsm/env`, inherited by the whole Hyprland session | [`fish/conf.d/00-macos-env.fish`](home/.config/fish/conf.d/00-macos-env.fish) adds Homebrew, `~/.local/bin`, Bun, sbg shims, and `SOPS_AGE_KEY_FILE` | Change both files together. |
| Kitty | Shared `kitty.conf` | [`kitty/macos.conf`](home/.config/kitty/macos.conf): font size, `shell fish`, `macos_option_as_alt`, titlebar | `kitty.conf` must end with `globinclude ${KITTY_OS}.conf`, so the override loads last. `globinclude` skips a missing file silently. Linux has no override file. |
| Clipboard | `wl-copy` | `pbcopy` | Shared scripts call [`dotfiles-copy`](home/.local/bin/dotfiles-copy). Zellij sets no `copy_command` and uses OSC 52. Yazi keymaps use `for = "linux"` / `for = "macos"`. |
| Optional tools in fish | — | — | Guard with `command -q` in `config.fish`. The wrapper functions (`ls`, `tree`, `ll`, `cat`) fall back to the plain command. |
| Arch-only applications | Hyprland, hypridle, hyprlock, hyprpaper, hyprsunset, Waybar, Mako, Fuzzel, UWSM, portals, `mimeapps.list` | — | Mark them `arch` in the manifest. |

Rules for the conventions above:

- Fish loads `conf.d/` files in name order. `00-macos-env.fish` must sort before
  `05-zellij.fish`, because Zellij is found through the Homebrew `PATH`.
- Platform-only files get a single-platform manifest row, so the other host
  never links them.
- Yazi plugins are pinned by revision and hash in
  `home/.config/yazi/package.toml`; never vendor plugin code. Local flavors
  under `yazi/flavors/` are user theme files and are tracked, together with
  their licences.

## Adding, changing, or removing a managed file

1. Place the file under `home/` at its `$HOME`-relative path, or `git rm` it.
2. Add, update, or delete its manifest row: narrowest platforms, an allowed
   validator, and `tested_version` per the table above.
3. If the change alters intended behaviour, update the content assertions in
   `tests/dotfiles-test.sh` to the new contract, and keep their intent. The
   assertions most often affected:
   - `test_shared_terminal_behavior_is_canonical`: Kitty and Zellij.
   - `test_shared_fish_yazi_and_fontconfig_are_portable`: fish guards, the macOS
     environment, and Yazi platform selectors.
   - `test_fontconfig_active_files_remain_byte_stable`: pins `fonts.conf` by
     SHA-256.
   - `test_hyprland_animations_preserve_values_and_curve_types`: the exact
     `hl.animation` lines.
   - `test_waybar_uses_lua_workspace_dispatch_and_uwsm_logout`

   After rewriting an assertion, break the file on purpose once and confirm the
   test fails.

## Verification (definition of done)

Run all of these, and report the results with numbers:

1. `./bin/dotfiles check` and `./bin/dotfiles check --target <other platform>`:
   no `BLOCKED` caused by repository files.
2. A native check for each changed application whose validator is installed.
   Examples:
   - `fish -n`;
   - `zellij --config <file> setup --check`;
   - `STARSHIP_CONFIG=<file> starship print-config`;
   - for Kitty, `kitty +runpy` with `kitty.config.load_config`.
3. `./bin/dotfiles diff`: synced files show `MATCH`, and every remaining `DRIFT`
   is explained.
4. A throwaway-home `install --apply` when manifest rows were added or removed.
   Every row for the host platform should produce one link, and none should
   come from the other platform.
5. The full suite, compared **per test** against an untouched tree. Some tests
   fail on hosts whose `stat`/`mv` differ from the fixtures, so the summary line
   alone proves nothing:

   ```bash
   bash tests/dotfiles-test.sh >"$SCRATCH/new.txt" 2>&1
   git stash -u -q && bash tests/dotfiles-test.sh >"$SCRATCH/base.txt" 2>&1; git stash pop -q
   diff <(grep -E '^(ok|not ok)' "$SCRATCH/base.txt") <(grep -E '^(ok|not ok)' "$SCRATCH/new.txt")
   ```

### Reading results

- `RUNTIME UNVERIFIED` is non-blocking. The native validator is not installed,
  or the file can only be proven inside a real session.
- `BLOCKED hyprland live-session` comes from `hyprctl configerrors` in the
  running compositor, not from this repository. The manager treats any output
  as a diagnostic, including whitespace. Inspect it with
  `hyprctl configerrors | od -c`.
- Claude Code rewrites `settings.json` when settings change in the app. A
  `DRIFT` there after install means the app replaced the symlink. Review it
  before copying it back.

## Pitfalls seen in this repository

- In a shell that has sourced the fish config, `cat`, `ls`, and `find` are
  wrappers or abbreviations. Use `command cat` in scripted checks.
- A kitty `include` placed before shared settings is overridden by them. Per-OS
  overrides belong at the end.
- Yazi 26 has no `--debug`. To smoke-test a config, start
  `YAZI_CONFIG_HOME=<dir> yazi` under `script`, with rows and columns set, and
  send `q`.
- Testing a clipboard helper writes to the user's real clipboard. Say so, or
  avoid doing it.

## Documentation and commits

- [`docs/compatibility/2026-08-30-platform-audit.md`](docs/compatibility/2026-08-30-platform-audit.md)
  is an append-only, dated record. For a decision that supersedes an earlier
  entry, add a new `## <Topic> — YYYY-MM-DD` section; never rewrite old
  entries. `test_documentation_records_operations_and_compatibility_evidence`
  greps it for specific evidence strings.
- Update this file and the README when a convention or workflow changes.
- Commit subjects use Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`,
  with an optional scope). The body lists what changed, grouped by area, and
  the checks run with their results. Example: `144 pass / 32 fail, identical
  per test to an untouched tree`. End with the attribution trailer your
  harness requires.
