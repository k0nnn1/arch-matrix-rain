# arch-matrix-rain

Arch Linux + Hyprland rice. Matrix Rain aesthetic — black and white, scanlines, CRT grain.

```
WM          Hyprland
Bar         Waybar (minimal top)
Terminal    Kitty + JetBrains Mono NF
Shell       Zsh + Oh-My-Zsh + Starship
Launcher    Wofi
Editor      Neovim (monochrome.nvim)
Monitor     btop (matrix theme)
Notify      Dunst
Wallpaper   Custom ASCII hacking demon (1920x1080)
Workspaces  Dynamic + hyprexpo overview
```

---

## Install

### Step 1 — Boot Arch ISO

1. Download the latest ISO from [archlinux.org/download](https://archlinux.org/download/)
2. Flash to USB: `dd if=archlinux-*.iso of=/dev/sdX bs=4M status=progress`
3. Boot from USB, select your second disk in BIOS

### Step 2 — archinstall

```bash
archinstall
```

Key selections:
- **Disk:** second disk only, default layout (ext4)
- **Profile:** Minimal (no DE)
- **Kernel:** linux or linux-zen
- **Audio:** Pipewire
- **Network:** NetworkManager
- **Extra packages:** `git base-devel`
- Create a non-root user, add to `wheel` group

Reboot into your new Arch install.

### Step 3 — Clone and run

```bash
git clone https://github.com/YOUR_USERNAME/arch-matrix-rain.git
cd arch-matrix-rain
bash install.sh
```

Log out, then start Hyprland:

```bash
Hyprland
```

---

## Keybindings

| Key | Action |
|-----|--------|
| `SUPER + ENTER` | Terminal (kitty) |
| `SUPER + SPACE` | App launcher (wofi) |
| `SUPER + TAB` | Workspace overview (hyprexpo) |
| `SUPER + Q` | Close window |
| `SUPER + F` | Fullscreen |
| `SUPER + SHIFT + F` | Toggle float |
| `SUPER + 1–0` | Switch workspace |
| `SUPER + SHIFT + 1–0` | Move window to workspace |
| `SUPER + [ / ]` | Prev / next workspace |
| `SUPER + H/J/K/L` | Move focus (vim keys) |
| `SUPER + P` | Screenshot selection |
| `SUPER + SHIFT + P` | Screenshot full screen |

---

## Structure

```
.
├── install.sh                    # Full setup script
├── wallpaper_hacking_demon.png   # 1920x1080 wallpaper
└── .config/
    ├── hypr/hyprland.conf
    ├── waybar/config.jsonc
    ├── waybar/style.css
    ├── kitty/kitty.conf
    ├── wofi/config
    ├── wofi/style.css
    ├── dunst/dunstrc
    ├── starship.toml
    └── btop/themes/matrix.theme
```
