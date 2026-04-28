#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  Matrix Rain Rice — Install Script
#  Run this after a clean archinstall base.
#  Usage: bash install.sh
# ─────────────────────────────────────────────────────────────
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config"

ok()   { echo -e "\033[1;37m[OK]\033[0m  $*"; }
info() { echo -e "\033[0;37m[..]\033[0m  $*"; }
err()  { echo -e "\033[0;37m[!!]\033[0m  $*"; }

# ── 0. Preflight ──────────────────────────────────────────────
if [ "$EUID" -eq 0 ]; then
    err "Don't run as root. Run as your regular user."
    exit 1
fi

# ── 1. Pacman packages ────────────────────────────────────────
info "Updating system and installing pacman packages..."
sudo pacman -Syu --noconfirm
sudo pacman -S --noconfirm --needed \
    hyprland \
    xdg-desktop-portal-hyprland \
    xdg-desktop-portal \
    polkit-kde-agent \
    waybar \
    wofi \
    dunst \
    kitty \
    swww \
    grim \
    slurp \
    wl-clipboard \
    playerctl \
    pavucontrol \
    pipewire \
    pipewire-pulse \
    wireplumber \
    networkmanager \
    network-manager-applet \
    btop \
    neovim \
    zsh \
    git \
    curl \
    unzip \
    base-devel \
    brightnessctl \
    ttf-jetbrains-mono-nerd
ok "Pacman packages installed."

# ── 2. yay (AUR helper) ───────────────────────────────────────
if ! command -v yay &>/dev/null; then
    info "Installing yay..."
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    (cd /tmp/yay && makepkg -si --noconfirm)
    rm -rf /tmp/yay
    ok "yay installed."
else
    ok "yay already installed."
fi

# ── 3. AUR packages ──────────────────────────────────────────
info "Installing AUR packages..."
yay -S --noconfirm --needed \
    hyprexpo-git \
    swww
ok "AUR packages installed."

# ── 4. Zsh + Oh-My-Zsh ───────────────────────────────────────
info "Setting up Zsh..."
chsh -s "$(which zsh)"

if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no CHSH=no sh -c \
        "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

# patch .zshrc plugins line
sed -i 's/^plugins=(git)/plugins=(git zsh-syntax-highlighting zsh-autosuggestions)/' \
    "$HOME/.zshrc" 2>/dev/null || true

# add starship init if not present
grep -q 'starship init' "$HOME/.zshrc" 2>/dev/null || \
    echo 'eval "$(starship init zsh)"' >> "$HOME/.zshrc"

ok "Zsh configured."

# ── 5. Starship ───────────────────────────────────────────────
if ! command -v starship &>/dev/null; then
    info "Installing Starship..."
    curl -sS https://starship.rs/install.sh | sh -s -- --yes
    ok "Starship installed."
else
    ok "Starship already installed."
fi

# ── 6. Neovim (lazy.nvim + monochrome theme) ─────────────────
info "Setting up Neovim..."
mkdir -p "$CONFIG/nvim/lua"

cat > "$CONFIG/nvim/init.lua" << 'EOF'
-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({ "git", "clone", "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    { "kdheepak/monochrome.nvim",
        lazy = false, priority = 1000,
        config = function()
            vim.cmd("colorscheme monochrome")
        end },
    { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },
    { "nvim-lualine/lualine.nvim",
        config = function()
            require("lualine").setup({ options = { theme = "auto" } })
        end },
})

vim.opt.number         = true
vim.opt.relativenumber = true
vim.opt.termguicolors  = true
vim.opt.expandtab      = true
vim.opt.tabstop        = 4
vim.opt.shiftwidth     = 4
vim.opt.cursorline     = true
vim.opt.scrolloff      = 8
EOF
ok "Neovim configured."

# ── 7. Copy dotfiles ─────────────────────────────────────────
info "Copying dotfiles..."
mkdir -p \
    "$CONFIG/hypr" \
    "$CONFIG/waybar" \
    "$CONFIG/kitty" \
    "$CONFIG/wofi" \
    "$CONFIG/dunst" \
    "$CONFIG/btop/themes" \
    "$HOME/screenshots"

cp "$DOTFILES_DIR/.config/hypr/hyprland.conf"   "$CONFIG/hypr/"
cp "$DOTFILES_DIR/.config/waybar/config.jsonc"  "$CONFIG/waybar/"
cp "$DOTFILES_DIR/.config/waybar/style.css"     "$CONFIG/waybar/"
cp "$DOTFILES_DIR/.config/kitty/kitty.conf"     "$CONFIG/kitty/"
cp "$DOTFILES_DIR/.config/wofi/config"          "$CONFIG/wofi/"
cp "$DOTFILES_DIR/.config/wofi/style.css"       "$CONFIG/wofi/"
cp "$DOTFILES_DIR/.config/dunst/dunstrc"        "$CONFIG/dunst/"
cp "$DOTFILES_DIR/.config/starship.toml"        "$CONFIG/"
cp "$DOTFILES_DIR/.config/btop/themes/matrix.theme" "$CONFIG/btop/themes/"
ok "Dotfiles copied."

# ── 8. Wallpaper ─────────────────────────────────────────────
info "Copying wallpaper..."
cp "$DOTFILES_DIR/wallpaper_hacking_demon.png" "$HOME/"
ok "Wallpaper copied to ~/wallpaper_hacking_demon.png"

# ── 9. Enable services ────────────────────────────────────────
info "Enabling services..."
systemctl --user enable --now pipewire.service    2>/dev/null || true
systemctl --user enable --now pipewire-pulse.service 2>/dev/null || true
systemctl --user enable --now wireplumber.service 2>/dev/null || true
sudo systemctl enable --now NetworkManager        2>/dev/null || true
ok "Services enabled."

# ── 10. Font cache ───────────────────────────────────────────
info "Rebuilding font cache..."
fc-cache -fv > /dev/null
ok "Font cache rebuilt."

# ── Done ─────────────────────────────────────────────────────
echo ""
echo "  ██████████████████████████████████████████"
echo "  INSTALL COMPLETE — Log out and start Hyprland"
echo "  Run: Hyprland"
echo "  ██████████████████████████████████████████"
echo ""
echo "  SUPER+ENTER  — terminal (kitty)"
echo "  SUPER+SPACE  — launcher (wofi)"
echo "  SUPER+TAB    — workspace overview (hyprexpo)"
echo "  SUPER+Q      — close window"
echo "  SUPER+1..0   — switch workspace"
echo ""
