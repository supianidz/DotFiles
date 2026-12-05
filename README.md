# DotFiles (Linux — Zorin OS 18.2 / Ubuntu 24.04)

Personal Linux workstation configuration (GNOME 46 Wayland, Nordic Winter Slate + Golden Frost palette).

## Usage

### Restore on a fresh machine
```bash
git clone -b linux git@github.com:supianidz/DotFiles.git ~/DotFiles
cd ~/DotFiles
./restore.sh --dry-run   # preview changes
./restore.sh             # apply (existing differing files are backed up to ~/.dotfiles-backup/)
```

Add to `~/.bashrc` (if not already present):
```bash
[ -f ~/.dotfiles/env ] && source ~/.dotfiles/env
[ -f ~/.dotfiles/alias ] && source ~/.dotfiles/alias
```

### Backup local changes to repo
```bash
./backup.sh              # sync from $HOME to repo + secret check
./backup.sh --push       # sync, commit, and push to origin/linux
```

## Structure

- `shell/` — Bash `env` (XDG-clean dev paths) and `alias`
- `bin/` — Local helper scripts (`brightness` via `ddcutil`, `copy` clipboard helper)
- `config/fastfetch/` — Custom Nordic Slate Fastfetch theme (Iosevka Nerd Font)
- `config/cava/` — Cava audio visualizer config (PipeWire/Pulse, Nordic gradient)
- `config/fontconfig/` — Subpixel RGB + slight hinting rendering (`10-rendering.conf`)
- `config/pipewire/` & `config/wireplumber/` — HQ resampling & Bluetooth codec preferences
- `config/tilix/` — Catppuccin Latte White terminal color scheme
- `config/systemd/user/` — Vicinae launcher daemon unit
- `icons/` — Custom SVG icons (`lerd`, `obs-tray` monochrome panel set)
- `gradle/` — Gradle daemon & JVM tuning

> Conky theme is tracked separately in [`supianidz/conky-auva-light`](https://github.com/supianidz/conky-auva-light).
