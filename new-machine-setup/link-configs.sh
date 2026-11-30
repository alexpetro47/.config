#!/bin/bash
#
# Symlink configuration files to expected locations
# Safe to re-run - uses ln -sf (force)
#
set -e

CONFIG_DIR="$HOME/.config"
log() { echo "[$(date +%H:%M:%S)] $*"; }

# Create symlink with backup
# Usage: link_config <source> <target>
_link_config() {
    local src="$1"
    local target="$2"

    if [ ! -e "$src" ]; then
        log "SKIP: Source does not exist: $src"
        return
    fi

    # If target exists and is not a symlink, back it up
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        local backup="${target}.backup-$(date +%Y%m%d-%H%M%S)"
        log "Backing up existing $target to $backup"
        mv "$target" "$backup"
    fi

    # Create parent directory if needed
    mkdir -p "$(dirname "$target")"

    ln -sf "$src" "$target"
    log "Linked: $target -> $src"
}

log "Creating symlinks..."

# =============================================================================
# HOME DIRECTORY SYMLINKS
# Files that expect to be in ~ rather than ~/.config
# =============================================================================

rm -f "$HOME/.zshrc"
_link_config "$CONFIG_DIR/zsh/.zshrc" "$HOME/.zshrc"
_link_config "$CONFIG_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
_link_config "$CONFIG_DIR/.xsessionrc" "$HOME/.xsessionrc"
# pi coding agent: configs & extensions
_link_config "$CONFIG_DIR/pi/settings.json" "$HOME/.pi/agent/settings.json"
for ext_dir in "$CONFIG_DIR"/pi/extensions/*/; do
  if [ -d "$ext_dir" ]; then
    ext_name=$(basename "$ext_dir")
    _link_config "$ext_dir" "$HOME/.pi/agent/extensions/$ext_name"
  fi
done

# =============================================================================
# XDG_CONFIG_HOME SYMLINKS
# Most configs are already in ~/.config, no action needed
# These are for configs that might be cloned elsewhere
# =============================================================================

# If repo is cloned somewhere other than ~/.config, uncomment these:
# _link_config "$REPO_DIR/nvim" "$CONFIG_DIR/nvim"
# _link_config "$REPO_DIR/alacritty" "$CONFIG_DIR/alacritty"
# _link_config "$REPO_DIR/i3" "$CONFIG_DIR/i3"
# _link_config "$REPO_DIR/polybar" "$CONFIG_DIR/polybar"
# _link_config "$REPO_DIR/rofi" "$CONFIG_DIR/rofi"
# _link_config "$REPO_DIR/picom" "$CONFIG_DIR/picom"
# _link_config "$REPO_DIR/btop" "$CONFIG_DIR/btop"
# _link_config "$REPO_DIR/kitty" "$CONFIG_DIR/kitty"
# _link_config "$REPO_DIR/lf" "$CONFIG_DIR/lf"
# _link_config "$REPO_DIR/flameshot" "$CONFIG_DIR/flameshot"
# _link_config "$REPO_DIR/pandoc" "$CONFIG_DIR/pandoc"

# =============================================================================
# LOCAL BIN SCRIPTS
# =============================================================================

mkdir -p "$HOME/.local/bin"

# Nerd dictation toggle (if exists)
if [ -f "$CONFIG_DIR/nerd-dictation/nerd-dictation-toggle" ]; then
    _link_config "$CONFIG_DIR/nerd-dictation/nerd-dictation-toggle" "$HOME/.local/bin/nerd-dictation-toggle"
fi

# Theme toggle (gruvbox dark/light)
if [ -f "$CONFIG_DIR/new-machine-setup/toggle-theme" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/toggle-theme" "$HOME/.local/bin/toggle-theme"
fi

# Focus mode toggle
if [ -f "$CONFIG_DIR/new-machine-setup/focus-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/focus-toggle" "$HOME/.local/bin/focus-toggle"
fi

# Screen recording toggle
if [ -f "$CONFIG_DIR/new-machine-setup/screen-record-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/screen-record-toggle" "$HOME/.local/bin/screen-record-toggle"
fi

# Lid suspend toggle and sync
if [ -f "$CONFIG_DIR/new-machine-setup/lid-suspend-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/lid-suspend-toggle" "$HOME/.local/bin/lid-suspend-toggle"
fi
if [ -f "$CONFIG_DIR/new-machine-setup/lid-suspend-sync" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/lid-suspend-sync" "$HOME/.local/bin/lid-suspend-sync"
fi

# VPN toggle and sync (Tailscale exit node)
if [ -f "$CONFIG_DIR/new-machine-setup/vpn-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/vpn-toggle" "$HOME/.local/bin/vpn-toggle"
fi
if [ -f "$CONFIG_DIR/new-machine-setup/vpn-sync" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/vpn-sync" "$HOME/.local/bin/vpn-sync"
fi

# Untick Brave remote debugging at login (i3 exec)
if [ -f "$CONFIG_DIR/new-machine-setup/brave-cdp-off" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/brave-cdp-off" "$HOME/.local/bin/brave-cdp-off"
fi

# daily_notes <-> Google Drive two-way sync (run every 15 min by daily-notes-sync.timer)
if [ -f "$CONFIG_DIR/new-machine-setup/daily-notes-sync" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/daily-notes-sync" "$HOME/.local/bin/daily-notes-sync"
fi

# Security drift check (run monthly by security-audit.timer)
if [ -f "$CONFIG_DIR/new-machine-setup/security-audit" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/security-audit" "$HOME/.local/bin/security-audit"
fi

# Voice chat (spoken conversation with a Claude agent)
for _vc in voice-chat voice-chat-parse voice-chat-tts voice-chat-speak-kokoro voice-chat-speak-xtts; do
    if [ -f "$CONFIG_DIR/new-machine-setup/$_vc" ]; then
        _link_config "$CONFIG_DIR/new-machine-setup/$_vc" "$HOME/.local/bin/$_vc"
    fi
done

# Backup scripts
if [ -f "$CONFIG_DIR/scripts/backup" ]; then
    _link_config "$CONFIG_DIR/scripts/backup" "$HOME/.local/bin/backup"
fi
if [ -f "$CONFIG_DIR/scripts/backup-repos" ]; then
    _link_config "$CONFIG_DIR/scripts/backup-repos" "$HOME/.local/bin/backup-repos"
fi
if [ -f "$CONFIG_DIR/scripts/backup-bitwarden" ]; then
    _link_config "$CONFIG_DIR/scripts/backup-bitwarden" "$HOME/.local/bin/backup-bitwarden"
fi
if [ -f "$CONFIG_DIR/scripts/backup-reminder" ]; then
    _link_config "$CONFIG_DIR/scripts/backup-reminder" "$HOME/.local/bin/backup-reminder"
fi

# Lock script (kills picom during lock)
if [ -f "$CONFIG_DIR/scripts/lock" ]; then
    _link_config "$CONFIG_DIR/scripts/lock" "$HOME/.local/bin/lock"
fi

# Real-time chord/note detector (popup toggle + engine)
if [ -f "$CONFIG_DIR/scripts/chord-detector" ]; then
    _link_config "$CONFIG_DIR/scripts/chord-detector" "$HOME/.local/bin/chord-detector"
fi
if [ -f "$CONFIG_DIR/scripts/chord-detector-popup" ]; then
    _link_config "$CONFIG_DIR/scripts/chord-detector-popup" "$HOME/.local/bin/chord-detector-popup"
fi

# cava audio visualizer popup toggle
if [ -f "$CONFIG_DIR/scripts/cava-popup" ]; then
    _link_config "$CONFIG_DIR/scripts/cava-popup" "$HOME/.local/bin/cava-popup"
fi

# Tmux sessionizer
if [ -f "$CONFIG_DIR/tmux-sessionizer/tmux-sessionizer" ]; then
    _link_config "$CONFIG_DIR/tmux-sessionizer/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
fi

# Voice dictation (v2 with background transcription)
if [ -f "$CONFIG_DIR/new-machine-setup/voice-dictation" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/voice-dictation" "$HOME/.local/bin/voice-dictation"
fi
if [ -f "$CONFIG_DIR/new-machine-setup/voice-dictation-transcribe" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/voice-dictation-transcribe" "$HOME/.local/bin/voice-dictation-transcribe"
fi

# Standup recorder (crash-safe long-form capture -> chunked local transcription)
if [ -f "$CONFIG_DIR/new-machine-setup/standup-record" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/standup-record" "$HOME/.local/bin/standup-record"
fi
if [ -f "$CONFIG_DIR/new-machine-setup/standup-transcribe-worker" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/standup-transcribe-worker" "$HOME/.local/bin/standup-transcribe-worker"
fi

# Screenshot (picom off → flameshot → picom on)
if [ -f "$CONFIG_DIR/new-machine-setup/screenshot" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/screenshot" "$HOME/.local/bin/screenshot"
fi

# deskctl (agent desktop control: screenshot + scaled xdotool)
if [ -f "$CONFIG_DIR/new-machine-setup/deskctl" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/deskctl" "$HOME/.local/bin/deskctl"
fi

# AirPods Bluetooth toggle
if [ -f "$CONFIG_DIR/new-machine-setup/airpods-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/airpods-toggle" "$HOME/.local/bin/airpods-toggle"
fi

# Picom compositor toggle
if [ -f "$CONFIG_DIR/new-machine-setup/picom-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/picom-toggle" "$HOME/.local/bin/picom-toggle"
fi

# Picom window opacity up / down
if [ -f "$CONFIG_DIR/new-machine-setup/picom-opacity" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/picom-opacity" "$HOME/.local/bin/picom-opacity"
fi

# CRT tube look toggle (picom window shader)
if [ -f "$CONFIG_DIR/new-machine-setup/crt-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/crt-toggle" "$HOME/.local/bin/crt-toggle"
fi

# Perf mode toggle (work/battery vs gaming power profile; root helper installed by gaming-setup.sh)
if [ -f "$CONFIG_DIR/new-machine-setup/perf-mode-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/perf-mode-toggle" "$HOME/.local/bin/perf-mode-toggle"
fi
if [ -f "$CONFIG_DIR/new-machine-setup/cp2077-settings" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/cp2077-settings" "$HOME/.local/bin/cp2077-settings"
fi

# Audio stem separation toggle (record system audio -> Demucs 4 stems)
if [ -f "$CONFIG_DIR/new-machine-setup/audio-stems-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/audio-stems-toggle" "$HOME/.local/bin/audio-stems-toggle"
fi

# SD card mount/eject toggle
if [ -f "$CONFIG_DIR/new-machine-setup/sdcard-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/sdcard-toggle" "$HOME/.local/bin/sdcard-toggle"
fi

# Chord/BPM/key analysis popup (captures stream -> full report)
if [ -f "$CONFIG_DIR/new-machine-setup/chord-analyze-popup" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/chord-analyze-popup" "$HOME/.local/bin/chord-analyze-popup"
fi

# Audio analysis helper (BPM/key/onset-slicing) used by audio-stems-toggle
if [ -f "$CONFIG_DIR/new-machine-setup/audio-analyze" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/audio-analyze" "$HOME/.local/bin/audio-analyze"
fi

# Guitar tab popup (record a riff -> engrave notation + tablature)
if [ -f "$CONFIG_DIR/new-machine-setup/guitar-tab-popup" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/guitar-tab-popup" "$HOME/.local/bin/guitar-tab-popup"
fi

# Ralf (ClawdBot CLI wrapper)
if [ -f "$CONFIG_DIR/new-machine-setup/ralf" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/ralf" "$HOME/.local/bin/ralf"
fi

# Desktop sprite toggle (animated on-screen character)
if [ -f "$CONFIG_DIR/new-machine-setup/sprite-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/sprite-toggle" "$HOME/.local/bin/sprite-toggle"
fi

# Lion wallpaper (video montage as the desktop background)
if [ -f "$CONFIG_DIR/new-machine-setup/lion-wallpaper" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/lion-wallpaper" "$HOME/.local/bin/lion-wallpaper"
fi

# Window ring toggle (purple light running around the focused i3 window)
if [ -f "$CONFIG_DIR/new-machine-setup/window-ring-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/window-ring-toggle" "$HOME/.local/bin/window-ring-toggle"
fi

# Black hole break reminder toggle (Ghostty shader terminal)
if [ -f "$CONFIG_DIR/new-machine-setup/blackhole-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/blackhole-toggle" "$HOME/.local/bin/blackhole-toggle"
fi

# Clipboard history + emoji popup
if [ -f "$CONFIG_DIR/new-machine-setup/clipboard-popup" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/clipboard-popup" "$HOME/.local/bin/clipboard-popup"
fi

# Screen highlighter toggle (gromit-mpx green marker)
if [ -f "$CONFIG_DIR/new-machine-setup/highlighter-toggle" ]; then
    _link_config "$CONFIG_DIR/new-machine-setup/highlighter-toggle" "$HOME/.local/bin/highlighter-toggle"
fi


# =============================================================================
# APPLICATION DATA DIRECTORIES
# =============================================================================

# Cap (cap.so) writes studio recordings into its app-data dir and exposes no
# setting to change the location, so point that dir at ~/Downloads.
# Uses `ln -sfn`, not the _link_config helper: the target is a *directory*
# symlink, and plain `ln -sf` would dereference it and create the link inside
# (~/.../recordings/Downloads) on every re-run.
cap_recordings="$HOME/.local/share/so.cap.desktop/recordings"
if [ -e "$cap_recordings" ] && [ ! -L "$cap_recordings" ]; then
    if [ -d "$cap_recordings" ] && [ -z "$(ls -A "$cap_recordings")" ]; then
        rmdir "$cap_recordings"
    else
        cap_backup="${cap_recordings}.backup-$(date +%Y%m%d-%H%M%S)"
        log "Backing up existing $cap_recordings to $cap_backup"
        mv "$cap_recordings" "$cap_backup"
    fi
fi
mkdir -p "$(dirname "$cap_recordings")"
ln -sfn "$HOME/Downloads" "$cap_recordings"
log "Linked: $cap_recordings -> $HOME/Downloads"


# =============================================================================
# CLEF AUTOFILL (Brave native-messaging host)
# =============================================================================
# Written, not symlinked: Brave needs an absolute "path". The extension itself is loaded once by hand
# (brave://extensions → Load unpacked → ~/.config/clef-autofill/extension); its manifest "key" pins the ID.
CLEF_HOST_DIR="$HOME/.config/BraveSoftware/Brave-Browser/NativeMessagingHosts"
mkdir -p "$CLEF_HOST_DIR"
cat > "$CLEF_HOST_DIR/com.alexpetro.clef_autofill.json" <<EOF_HOST
{"name": "com.alexpetro.clef_autofill", "description": "Clef autofill host", "path": "$CONFIG_DIR/new-machine-setup/clef-autofill", "type": "stdio", "allowed_origins": ["chrome-extension://egaljlidplkjfoifnlpghnnhcjicfbhk/"]}
EOF_HOST
log "Clef autofill native host registered"

# =============================================================================
# DESKTOP ENTRIES
# =============================================================================

mkdir -p "$HOME/.local/share/applications"

# Jupyter Lab
if [ -f "$CONFIG_DIR/applications/jupyter-lab.desktop" ]; then
    _link_config "$CONFIG_DIR/applications/jupyter-lab.desktop" "$HOME/.local/share/applications/jupyter-lab.desktop"
fi

# =============================================================================
# SSH KEY CACHING
# =============================================================================
# SSH_AUTH_SOCK is gpg-agent. First use of the passphrase-protected key adds it to the agent,
# which then asks at most once per 8h. Written, not symlinked: ssh rejects a group-writable
# config, and a fresh clone's umask leaves repo files 664.
if [ ! -f "$HOME/.ssh/config" ]; then
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    printf 'Host *\n    AddKeysToAgent yes\n' > "$HOME/.ssh/config"
    chmod 600 "$HOME/.ssh/config"
    log "~/.ssh/config written (AddKeysToAgent)"
fi
if ! grep -qs '^default-cache-ttl-ssh' "$HOME/.gnupg/gpg-agent.conf"; then
    mkdir -p "$HOME/.gnupg" && chmod 700 "$HOME/.gnupg"
    printf 'default-cache-ttl-ssh 28800\nmax-cache-ttl-ssh 28800\n' >> "$HOME/.gnupg/gpg-agent.conf"
    gpgconf --reload gpg-agent 2>/dev/null || true
    log "gpg-agent ssh cache set to 8h"
fi

log "Symlink creation complete!"
