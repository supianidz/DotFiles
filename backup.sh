#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTO_PUSH=false

if [[ "${1:-}" == "--push" ]]; then
  AUTO_PUSH=true
fi

# Format: "source_under_HOME|dest_in_repo"
FILES=(
  ".dotfiles/alias|shell/alias"
  ".dotfiles/env|shell/env"
  ".dotfiles/zshrc|shell/zshrc"
  ".dotfiles/gitconfig|shell/gitconfig"
  ".dotfiles/install.sh|shell/install.sh"
  ".local/bin/brightness|bin/brightness"
  ".local/bin/copy|bin/copy"
  ".config/fastfetch/config.jsonc|config/fastfetch/config.jsonc"
  ".config/cava/config|config/cava/config"
  ".config/fontconfig/conf.d/10-rendering.conf|config/fontconfig/conf.d/10-rendering.conf"
  ".config/pipewire/pipewire.conf.d/99-hq-audio.conf|config/pipewire/pipewire.conf.d/99-hq-audio.conf"
  ".config/pipewire/client.conf.d/99-hq-audio.conf|config/pipewire/client.conf.d/99-hq-audio.conf"
  ".config/pipewire/pipewire-pulse.conf.d/99-hq-audio.conf|config/pipewire/pipewire-pulse.conf.d/99-hq-audio.conf"
  ".config/wireplumber/bluetooth.lua.d/51-bluez-hq.lua|config/wireplumber/bluetooth.lua.d/51-bluez-hq.lua"
  ".config/tilix/schemes/catppuccin-latte-white.json|config/tilix/schemes/catppuccin-latte-white.json"
  ".config/systemd/user/vicinae.service|config/systemd/user/vicinae.service"
  ".local/share/icons/hicolor/scalable/apps/lerd.svg|icons/lerd.svg"
  ".local/share/icons/hicolor/scalable/apps/obs-tray.svg|icons/obs-tray.svg"
  ".local/share/icons/hicolor/scalable/apps/obs-tray-active.svg|icons/obs-tray-active.svg"
  ".local/share/icons/hicolor/scalable/apps/obs-tray-paused.svg|icons/obs-tray-paused.svg"
  ".local/share/gradle/gradle.properties|gradle/gradle.properties"
)

copied=0
skipped=0

for entry in "${FILES[@]}"; do
  src="$HOME/${entry%%|*}"
  dst="$REPO_DIR/${entry##*|}"
  if [[ -f "$src" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -p "$src" "$dst"
    copied=$((copied + 1))
  else
    echo "skip (missing): $src"
    skipped=$((skipped + 1))
  fi
done

# Safety scan before committing to public repo
if grep -rnEi '(password|secret|token|api_key|private_key)' \
  "$REPO_DIR/shell" "$REPO_DIR/bin" "$REPO_DIR/config" "$REPO_DIR/gradle" 2>/dev/null; then
  echo "ERROR: Potential secret detected! Aborting." >&2
  exit 1
fi

echo "Backup synced: $copied copied, $skipped skipped."
cd "$REPO_DIR"
git status -s

if [[ "$AUTO_PUSH" == true ]]; then
  if git diff --quiet && git diff --cached --quiet && [[ -z "$(git ls-files --others --exclude-standard)" ]]; then
    echo "No changes to commit."
  else
    git add -A
    git commit -m "chore: sync linux dotfiles ($(date +%Y-%m-%d))"
    git push origin linux
    echo "Pushed to origin/linux."
  fi
fi
