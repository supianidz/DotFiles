#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKED_UP=false

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  echo "[DRY-RUN] No files will be modified."
fi

# Format: "src_in_repo|dest_under_HOME"
FILES=(
  "shell/alias|.dotfiles/alias"
  "shell/env|.dotfiles/env"
  "shell/zshrc|.dotfiles/zshrc"
  "shell/gitconfig|.dotfiles/gitconfig"
  "shell/install.sh|.dotfiles/install.sh"
  "bin/brightness|.local/bin/brightness"
  "bin/copy|.local/bin/copy"
  "config/fastfetch/config.jsonc|.config/fastfetch/config.jsonc"
  "config/cava/config|.config/cava/config"
  "config/fontconfig/conf.d/10-rendering.conf|.config/fontconfig/conf.d/10-rendering.conf"
  "config/pipewire/pipewire.conf.d/99-hq-audio.conf|.config/pipewire/pipewire.conf.d/99-hq-audio.conf"
  "config/pipewire/client.conf.d/99-hq-audio.conf|.config/pipewire/client.conf.d/99-hq-audio.conf"
  "config/pipewire/pipewire-pulse.conf.d/99-hq-audio.conf|.config/pipewire/pipewire-pulse.conf.d/99-hq-audio.conf"
  "config/wireplumber/bluetooth.lua.d/51-bluez-hq.lua|.config/wireplumber/bluetooth.lua.d/51-bluez-hq.lua"
  "config/tilix/schemes/catppuccin-latte-white.json|.config/tilix/schemes/catppuccin-latte-white.json"
  "config/systemd/user/vicinae.service|.config/systemd/user/vicinae.service"
  "icons/lerd.svg|.local/share/icons/hicolor/scalable/apps/lerd.svg"
  "icons/obs-tray.svg|.local/share/icons/hicolor/scalable/apps/obs-tray.svg"
  "icons/obs-tray-active.svg|.local/share/icons/hicolor/scalable/apps/obs-tray-active.svg"
  "icons/obs-tray-paused.svg|.local/share/icons/hicolor/scalable/apps/obs-tray-paused.svg"
  "gradle/gradle.properties|.local/share/gradle/gradle.properties"
)

for entry in "${FILES[@]}"; do
  src="$REPO_DIR/${entry%%|*}"
  dst="$HOME/${entry##*|}"
  [[ -f "$src" ]] || continue

  if [[ -f "$dst" ]] && cmp -s "$src" "$dst"; then
    echo "unchanged: $dst"
    continue
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "would restore: $src -> $dst"
    continue
  fi

  if [[ -f "$dst" ]]; then
    bpath="$BACKUP_DIR/${entry##*|}"
    mkdir -p "$(dirname "$bpath")"
    cp -p "$dst" "$bpath"
    BACKED_UP=true
  fi

  mkdir -p "$(dirname "$dst")"
  cp -p "$src" "$dst"
  echo "restored: $dst"
done

if [[ "$DRY_RUN" == false ]]; then
  chmod +x "$HOME/.local/bin/brightness" "$HOME/.local/bin/copy" 2>/dev/null || true

  # Sync OBS tray icons to 22x22 & 24x24 for Qt/GTK panel lookup
  for sz in 22x22 24x24; do
    mkdir -p "$HOME/.local/share/icons/hicolor/$sz/apps"
    cp -f "$HOME/.local/share/icons/hicolor/scalable/apps"/obs-tray*.svg \
      "$HOME/.local/share/icons/hicolor/$sz/apps/" 2>/dev/null || true
  done

  # Refresh caches & user systemd
  command -v fc-cache >/dev/null && fc-cache -f >/dev/null 2>&1 || true
  command -v gtk-update-icon-cache >/dev/null && \
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
  command -v systemctl >/dev/null && systemctl --user daemon-reload >/dev/null 2>&1 || true

  if [[ "$BACKED_UP" == true ]]; then
    echo "Previous differing files backed up to: $BACKUP_DIR"
  fi
  echo "Restore complete. Source ~/.dotfiles/env & ~/.dotfiles/alias from ~/.bashrc if not yet added."
fi
