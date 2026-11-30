See `README.md` for setup instructions.

**New files**: When creating new files in this repo, ask user if they want them whitelisted in `.gitignore`.

**New tools**: When suggesting tool installations, offer both options:
1. `install-packages.sh` - automated, runs on every fresh machine
2. `additional-installs.md` - documented manual step, for optional/situational tools

**Reproducibility**: All changes must be reproducible on a fresh machine. Either:
1. Install script (`install-packages.sh`, `link-configs.sh`, `configure-system.sh`)
2. Passive config (tracked file, symlinked or in XDG path)
3. Documented manual step (`additional-installs.md`)

## Config Changes

| Change | Where |
|--------|-------|
| APT package | `install-packages.sh` → apt block |
| UV/Cargo/Go tool | `install-packages.sh` → respective section |
| Custom binary | `install-packages.sh` → `if ! installed` block |
| New config file | `.gitignore` whitelist + `link-configs.sh` symlink |
| New script | `new-machine-setup/<script>` + `.gitignore` whitelist + `link-configs.sh` symlink to `~/.local/bin/` |
| Tool substitution | install script + `.zshrc` aliases |
| Optional tool | `README.md` → Extras section |

## Idempotency

Scripts are designed for safe re-runs:
- **APT packages**: Always runs `apt install` (apt handles already-installed)
- **Custom binaries**: `if ! installed <cmd>` check before install
- **Symlinks**: Checks if already linked correctly before creating

## Keybindings

| Key | Action |
|-----|--------|
| `Alt+Shift+t` | Launch Telegram (Flatpak wrapper `~/.local/bin/telegram`) |
| `Alt+Shift+n` | Toggle focus mode (notifications) |
| `Alt+Shift+b` | Toggle polybar |
| `Alt+Ctrl+t` | Toggle light/dark theme (`toggle-theme`: tinty → kitty/tmux/zsh/polybar/i3, GTK + portal color-scheme → Brave/Chrome set to "Device", Claude Code `theme`) |
| `Alt+Ctrl+s` | Toggle screensaver-only (`lion-wallpaper saver`: empty i3 workspace `saver` with polybar hidden, so nothing covers the clip montage; again returns to the previous workspace). The montage itself autostarts with i3 behind every window; its clips are pinned in `new-machine-setup/lion-wallpaper-clips.txt` (`lion-wallpaper find` adds new ones, `fetch` downloads them to `~/.local/share/lion-wallpaper`) |
| `Alt+Ctrl+c` | Toggle CRT tube look (`crt-toggle`: picom window shader `picom/crt.glsl` warps every window in screen space into one convex screen, plus scanlines, rolling glow, flicker, grain, sparks. Switches picom to the `glx` backend while on, back to `egl` when off; picom redraws every frame while on) |
| `Super+Ctrl+v` | Toggle screen recording (zenity setup: full screen/region via slop, fps, optional system audio; ffmpeg → ~/Downloads, polybar dot while recording) |
| `Alt+l` | Toggle lid suspend (stay awake when closed) |
| `Alt+Shift+a` (Brave) | Clef autofill: Brave extension `clef-autofill/extension` sends the page's empty fields to native host `new-machine-setup/clef-autofill`; Cloudflare Clef matches each to an `AUTOFILL_*` bws key name (never sees values), host returns values, extension types them. Never submits, skips checkboxes/passwords. `~/.cache/clef-autofill/fake-profile.json` overrides bws for testing; log `~/.cache/clef-autofill.log` |
| `Alt+i` | Toggle VPN (Tailscale exit node through DO droplet) |
| `Alt+Shift+p` | Toggle picom compositor |
| `Alt+Shift+o` | Toggle perf mode (gaming) vs work mode (battery): `platform_profile` + CPU EPP via root helper `/usr/local/sbin/perf-mode-apply` (sudoers NOPASSWD, installed by `gaming-setup.sh` / `GAMING=1`), picom off in perf. Live, no reboot. Polybar speedometer while on. TLP re-applies EPP on AC plug/unplug |
| `Alt+Shift+s` | Toggle audio recording → split into 4 stems (Demucs) |
| `Alt+Shift+e` | Type my email into the focused window (xdotool; chord detector popup binding is commented out) |
| `Alt+Shift+m` | Toggle cava audio spectrum visualizer popup |
| `Alt+Shift+u` | Mount SD card / press again to eject (notifies status) |
| `Alt+Shift+x` | Capture stream → BPM/key/chord-progression/structure report popup (saved to ~/Music/analysis, opens Thunar) |
| `Alt+Shift+g` | Guitar tab popup (record a riff off the interface → guitar-tabber transcribes it into your library and opens the local web player showing notation + tab with a cursor that follows the recorded audio; Enter stops recording, keybind again to cancel) |
| `Alt+p` | Toggle desktop sprite (animated Ryu wanders/idles/attacks/somersaults plus tatsu, shoryuken, hadouken, taunt, dash, moonwalk on screen edges; superhero landing when dropped from height; drag to any edge, double-click to attack, right-click to close) |
| `Alt+Ctrl+r` | Toggle window ring (two purple comets run around the focused i3 window's edge over a dim ring; click-through PySide6 overlay following i3 IPC, `window-ring/ring.py`; autostarts with i3) |
| `Alt+Shift+h` | Toggle screen highlighter (draw over the screen with a thick green marker via gromit-mpx; right-click erases, toggle again clears and exits) |
| `Alt+Shift+j` | Start / hang up a spoken voice-chat call with a Claude agent (push-to-talk: speak, then press to send a turn; Groq Whisper STT → headless `claude -p` streaming → sentence-chunked Kokoro TTS, espeak-ng fallback; conversation remembered across turns via `--resume`, reset each call; polybar cycles mic/hourglass/speaker) |
| `Alt+Shift+k` / AirPod double-press | Send the current turn (`XF86AudioNext` sends while a call is engaged, else falls through to Spotify next-track) |
| `Alt+Ctrl+v` | Clipboard history + emoji popup (lists the last 10 clipboard entries via greenclip in a bordered table; press j/k/l/;/'/n/m/,/./ to pick a row newest-first, e to search all emojis via rofimoji; the pick auto-pastes into the window you came from - Ctrl+Shift+V into terminals, Ctrl+V elsewhere; keybind again to dismiss) |

## Theme

- `tinty apply <scheme>` - apply any base16 scheme
- `tinty list | grep <name>` - find schemes
- Config: `~/.config/theme-schemes` (dark/light toggle preferences)

## Backup

```bash
backup              # interactive menu
backup --all        # bitwarden + repos
backup --repos      # GitHub repos → git bundles
backup --bitwarden  # bw password vault + bws machine secrets
backup --dry-run    # preview repo sync
```

- Repos: `git clone --mirror` each entry in `rclone/backup-repos.txt` → `gdrive:BACKUPS/repos/<name>-YYYYMMDD.bundle`, keeps 3. Backs up the **remote**, so uncommitted work is covered by nothing. Private repos auth via `gh auth token`, not the git credential helper.
- Bitwarden: local `~/.local/share/bitwarden-backup/` (keeps 7 of each), remote `gdrive:BACKUPS/bitwarden/`. `vault-*.json` = `bw` vault, Bitwarden-encrypted; `secrets-*.json.gpg` = `bws` secrets, gpg AES256. One typed passphrase for both — never from bws or the keyring, so it can't be automated. Restore: `.docs/features/backup.md`
- Repos manifest: `rclone/backup-repos.txt` — one GitHub URL or `owner/name` per line
- Reminder: `backup-reminder.timer` (daily) nags via dunst once the newest bitwarden backup is >30 days old; left-click runs it via zenity password boxes. Needs `mouse_left_click = do_action` in dunstrc. Units in `systemd/user/`, enabled by `configure-system.sh`
- Setup: `rclone config` → create remote named `gdrive` (see `additional-installs.md`). rclone's shared Drive client_id is retired during 2026 — make your own before then or every backup path breaks
- First run: `bw login` for Bitwarden

## Daily Notes Sync

`daily-notes-sync` (`new-machine-setup/daily-notes-sync`): `rclone bisync` of `~/Documents/daily_notes` ↔ `gdrive:daily_notes`, every 15 min via `daily-notes-sync.timer`.

- Two-way: Drive edits come back to the laptop and show up as uncommitted git changes. GitHub stays the versioned copy; `.git/` is excluded (`rclone/daily-notes-filter.txt`), the git-ignored `*.mp4` files are included.
- Same file edited on both sides: newer wins, the other is kept as `<name>.conflict1`.
- New machine, or after editing the filter file: run `daily-notes-sync --resync` once. Until then every timer run aborts and sends a critical dunst notification.
- Logs: `journalctl --user -u daily-notes-sync`. Preview: `daily-notes-sync --dry-run`.

## Tmux Sessionizer

Source: `~/.config/tmux-sessionizer/tmux-sessionizer` (symlinked to `~/.local/bin/`)

Config: `~/.config/tmux-sessionizer/tmux-sessionizer.conf`
- `TS_EXTRA_SEARCH_PATHS` - directories to search (format: `"path:depth"`)
- `TS_BLACKLIST` - regex patterns to exclude from results




