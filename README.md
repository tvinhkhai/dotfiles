# ⚡ Personal Dotfiles & Terminal Workstation

> Fully keyboard-centric developer workstation for Windows & WSL 2 (Debian), featuring **Helix**, **Yazi**, **Lazygit**, **Herdr**, **Starship**, and **Zsh**, styled consistently in **Gruvbox**.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│ 🖥️ Terminal Host: Windows Terminal (JetBrains Mono NF)       │
│ 🪟 Multiplexer: Herdr (AI-agent tracking, socket API)       │
├──────────────┬───────────────────────────────┬──────────────┤
│ 📂 Explorer  │ ✍️ Code Editor                 │ 🐙 Git TUI   │
│    yazi      │    Helix (Modal, Tree-sitter) │    lazygit   │
├──────────────┴───────────────────────────────┴──────────────┤
│ 🚀 CLI Toolbelt: zoxide • ripgrep • fd • fzf • eza • bat    │
│ 🐚 Shells: PowerShell 7 (Host) & Zsh + Starship (WSL 2)     │
└─────────────────────────────────────────────────────────────┘
```

---

## 🚀 5-Minute Fresh PC Quickstart

### On a New Windows PC:

Open **PowerShell 7** as user and run:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
git clone git@github.com:tvinhkhai/dotfiles.git ~/dotfiles
~/dotfiles/install.ps1
```

### Inside WSL 2 (Debian/Ubuntu):

```bash
git clone git@github.com:tvinhkhai/dotfiles.git ~/dotfiles
chmod +x ~/dotfiles/install.sh
~/dotfiles/install.sh
```

---

## 📂 Repository Layout

```text
dotfiles/
├── install.ps1               # Automated Windows bootstrap script
├── install.sh                # Automated WSL/Linux bootstrap script
├── README.md
└── config/
    ├── helix/
    │   └── config.toml       # Gruvbox theme, cursor shapes, relative lines
    ├── herdr/
    │   └── config.toml       # Prefix keys, splits, agent state monitor
    ├── lazygit/
    │   └── config.yml        # Helix preset integration
    ├── yazi/
    │   ├── yazi.toml         # Opener rules (Helix %s)
    │   └── theme.toml        # Gruvbox flavor
    ├── powershell/
    │   └── Microsoft.PowerShell_profile.ps1 # Aliases, starship, zoxide, WSL_UTF8
    └── zsh/
        └── .zshrc            # Linux daily driver profile
```
