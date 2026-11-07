#!/usr/bin/env bash
# ==============================================================================
# 🐧 Fresh WSL 2 / Debian Setup Bootstrap Script
# ==============================================================================
# Usage inside WSL 2:
#   cd ~/dotfiles && ./install.sh
# ==============================================================================
set -e

echo "═══════════════════════════════════════════════════════════"
echo " 🐧 Provisioning Linux / WSL 2 Developer Environment...    "
echo "═══════════════════════════════════════════════════════════"

# 1. Update and Base Packages
echo "📦 [1/4] Installing system essentials via apt..."
sudo apt update && sudo apt install -y zsh curl git build-essential fzf ripgrep

# 2. Check Homebrew
if ! command -v brew &> /dev/null; then
    echo "📦 [2/4] Installing Homebrew on Linux..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# 3. Brew Packages
echo "⚡ [3/4] Installing CLI & TUI utilities via brew..."
brew install helix lazygit yazi starship zoxide eza bat herdr

# Install Yazi Gruvbox Flavor
ya pkg add bennyyip/gruvbox-dark || true

# 4. Link Configurations
echo "🔗 [4/4] Linking configurations..."
DOTDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/config"

mkdir -p ~/.config/helix ~/.config/yazi ~/.config/lazygit ~/.config/herdr ~/.zsh

ln -sf "$DOTDIR/helix/config.toml" ~/.config/helix/config.toml
ln -sf "$DOTDIR/yazi/yazi.toml" ~/.config/yazi/yazi.toml
ln -sf "$DOTDIR/yazi/theme.toml" ~/.config/yazi/theme.toml
ln -sf "$DOTDIR/lazygit/config.yml" ~/.config/lazygit/config.yml
ln -sf "$DOTDIR/herdr/config.toml" ~/.config/herdr/config.toml
ln -sf "$DOTDIR/zsh/.zshrc" ~/.zshrc

# Clone Zsh plugins if missing
if [ ! -d ~/.zsh/zsh-autosuggestions ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/zsh-autosuggestions
fi
if [ ! -d ~/.zsh/zsh-syntax-highlighting ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.zsh/zsh-syntax-highlighting
fi

echo "✨ WSL Debian Provisioning Complete! Switch default shell: chsh -s \$(which zsh)"
