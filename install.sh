#!/usr/bin/env bash
# ==============================================================================
# Fresh WSL 2 / Debian Setup Bootstrap Script
# ==============================================================================
# Usage:
#   ./install.sh                  # Full setup + safe symlink backup
#   ./install.sh --links-only     # Only manage symlinks (skip apt/brew installs)
#   ./install.sh --tools helix,yazi
#   ./install.sh --dry-run        # Preview changes without modifying
#   ./install.sh --force          # Overwrite existing files / link even if tool missing
# ==============================================================================
set -euo pipefail

LINKS_ONLY=false
FORCE=false
DRY_RUN=false
SELECTED_TOOLS=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --links-only) LINKS_ONLY=true; shift ;;
        --force)      FORCE=true; shift ;;
        --dry-run)    DRY_RUN=true; shift ;;
        --tools)      SELECTED_TOOLS="${2:-}"; shift 2 ;;
        -h|--help)
            sed -n '2,10p' "$0"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

should_process_tool() {
    local tool="$1"
    if [[ -z "$SELECTED_TOOLS" ]]; then
        return 0
    fi
    IFS=',' read -ra items <<< "$SELECTED_TOOLS"
    for item in "${items[@]}"; do
        if [[ "${item,,}" == "${tool,,}" ]]; then
            return 0
        fi
    done
    return 1
}

echo "==========================================================="
echo " Provisioning Linux / WSL 2 Developer Environment...       "
echo "==========================================================="

if [[ "$LINKS_ONLY" == false ]]; then
    # 1. Update and Base Packages
    echo "[1/4] Installing system essentials via apt..."
    if [[ "$DRY_RUN" == true ]]; then
        echo "[DRY-RUN] Would run apt update & install zsh curl git build-essential fzf ripgrep"
    else
        sudo apt update && sudo apt install -y zsh curl git build-essential fzf ripgrep
    fi

    # 2. Check Homebrew
    if ! command -v brew &> /dev/null; then
        echo "[2/4] Installing Homebrew on Linux..."
        if [[ "$DRY_RUN" == true ]]; then
            echo "[DRY-RUN] Would install Homebrew"
        else
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
            eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
        fi
    fi

    # 3. Brew Packages
    echo "[3/4] Installing CLI & TUI utilities via brew..."
    BREW_PACKAGES=(helix lazygit yazi starship zoxide eza bat herdr)
    for pkg in "${BREW_PACKAGES[@]}"; do
        if ! should_process_tool "$pkg"; then continue; fi
        if [[ "$DRY_RUN" == true ]]; then
            echo "[DRY-RUN] Would run: brew install $pkg"
        else
            brew install "$pkg"
        fi
    done

    if should_process_tool "yazi" && command -v ya &> /dev/null && [[ "$DRY_RUN" == false ]]; then
        ya pkg add bennyyip/gruvbox-dark || true
    fi

    # Clone Zsh plugins if missing
    if should_process_tool "zsh" && [[ "$DRY_RUN" == false ]]; then
        mkdir -p ~/.zsh
        if [[ ! -d ~/.zsh/zsh-autosuggestions ]]; then
            git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/zsh-autosuggestions
        fi
        if [[ ! -d ~/.zsh/zsh-syntax-highlighting ]]; then
            git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.zsh/zsh-syntax-highlighting
        fi
    fi
else
    echo "[--links-only] Skipping package installation."
fi

# 4. Declarative Config Symlinks
echo "[4/4] Linking configurations..."
DOTDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/config"

# Format: "tool|command|source_rel|target"
CONFIG_LINKS=(
    "helix|hx|helix/config.toml|$HOME/.config/helix/config.toml"
    "yazi|yazi|yazi/yazi.toml|$HOME/.config/yazi/yazi.toml"
    "yazi|yazi|yazi/theme.toml|$HOME/.config/yazi/theme.toml"
    "lazygit|lazygit|lazygit/config.yml|$HOME/.config/lazygit/config.yml"
    "herdr|herdr|herdr/config.toml|$HOME/.config/herdr/config.toml"
    "zsh|zsh|zsh/.zshrc|$HOME/.zshrc"
)

ensure_symlink() {
    local tool="$1"
    local cmd="$2"
    local src="$3"
    local dst="$4"

    if [[ ! -e "$src" ]]; then
        echo "[SKIP] ($tool) Source missing in repo: $src"
        return 0
    fi

    if [[ -n "$cmd" ]] && ! command -v "$cmd" &> /dev/null && [[ "$FORCE" == false ]]; then
        echo "[SKIP] ($tool) Command '$cmd' not found (use --force to link anyway)"
        return 0
    fi

    local resolved_src
    resolved_src="$(readlink -f "$src")"

    if [[ -L "$dst" ]]; then
        local current_target
        current_target="$(readlink -f "$dst" || true)"
        if [[ "$current_target" == "$resolved_src" ]]; then
            echo "[OK]   ($tool) Already linked: $dst"
            return 0
        fi
        if [[ "$DRY_RUN" == true ]]; then
            echo "[DRY-RUN] ($tool) Would update symlink: $dst -> $resolved_src"
            return 0
        fi
        rm -f "$dst"
    elif [[ -e "$dst" ]]; then
        if [[ "$FORCE" == true ]]; then
            if [[ "$DRY_RUN" == true ]]; then
                echo "[DRY-RUN] ($tool) Would overwrite existing file: $dst -> $resolved_src"
                return 0
            fi
            rm -f "$dst"
        else
            local stamp
            stamp="$(date +%Y%m%d-%H%M%S)"
            local backup="${dst}.bak.${stamp}"
            if [[ "$DRY_RUN" == true ]]; then
                echo "[DRY-RUN] ($tool) Would back up $dst -> $backup and link -> $resolved_src"
                return 0
            fi
            mv "$dst" "$backup"
            echo "[BACKUP] ($tool) Moved existing file to $backup"
        fi
    else
        if [[ "$DRY_RUN" == true ]]; then
            echo "[DRY-RUN] ($tool) Would link: $dst -> $resolved_src"
            return 0
        fi
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s "$resolved_src" "$dst"
    echo "[LINK] ($tool) $dst -> $resolved_src"
}

for entry in "${CONFIG_LINKS[@]}"; do
    IFS='|' read -r tool cmd src_rel dst <<< "$entry"
    if ! should_process_tool "$tool"; then continue; fi
    ensure_symlink "$tool" "$cmd" "$DOTDIR/$src_rel" "$dst"
done

echo "WSL Debian Provisioning Complete! Switch default shell: chsh -s \$(which zsh)"
