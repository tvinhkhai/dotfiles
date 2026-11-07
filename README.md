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
├── README.md                 # Overview & setup instructions
├── USAGE.md                  # Detailed quick reference cheat sheet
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

---

## 🧭 Daily Workflow: The Navigation Triangle

Your daily editing and development loop runs inside **Herdr**:

```
                  ┌───────────────────────┐
                  │        HERDR          │
                  │ (Workspace & Splits)  │
                  └──────────┬────────────┘
                             │
            ┌────────────────┴────────────────┐
            ▼                                 ▼
   ┌─────────────────┐               ┌─────────────────┐
   │      YAZI       │  Enter / l    │     HELIX       │
   │ (File Explorer) ├──────────────►│ (Modal Editor)  │
   └────────┬────────┘               └────────┬────────┘
            │                                 │
            │   e (edit modified files)       │
            └────────►┌──────────────┐◄───────┘
                      │   LAZYGIT    │   :wq
                      │  (Git TUI)   │
                      └──────────────┘
```

---

## 📖 Quick Usage Guide

### 🪟 1. Herdr: Terminal Multiplexer & Agent Supervisor

Herdr organizes your screen into tiled panes and tracks background tasks and AI coding agents.

> [!NOTE]
> All Herdr commands start with the **Prefix**: Press **`Ctrl + b`**, release, then press the action key.

| Action | Shortcut | What it does |
| :--- | :--- | :--- |
| **Split Side-by-Side** | `Ctrl + b` then **`v`** | Vertical split (creates a pane on the right) |
| **Split Top / Bottom** | `Ctrl + b` then **`-`** | Horizontal split (creates a pane below) |
| **Focus Left / Down / Up / Right** | `Ctrl + b` then **`h` / `j` / `k` / `l`** | Switch focus between panes (or click with mouse) |
| **Zoom / Fullscreen Toggle** | `Ctrl + b` then **`z`** | Maximize current pane to full screen; press again to un-zoom |
| **Close Pane** | `Ctrl + b` then **`x`** | Closes active pane |
| **Detach Session** | `Ctrl + b` then **`q`** | Closes the UI, but **all processes keep running in background** |
| **Re-attach Session** | `herdr` | Reopens your exact layout from where you left off |
| **Help Sheet** | `Ctrl + b` then **`?`** | Quick cheat sheet overlay |

---

### 📂 2. Yazi: Blazing-Fast File Navigator

Launch via your shell wrapper: `y` *(automatically changes your shell working directory on exit)*.

| Action | Key | Description |
| :--- | :--- | :--- |
| **Step Into / Open File** | **`l`** or **`Enter`** | If folder: enters folder. If file: **opens instantly in Helix!** |
| **Step Back Out** | **`h`** | Go to parent directory |
| **Up / Down** | **`k`** / **`j`** | Navigate file list |
| **Select / Multi-select** | **`Space`** | Check / uncheck files for batch operations |
| **Yank (Copy)** | **`y`** | Copy selected files |
| **Cut** | **`x`** | Cut selected files |
| **Paste** | **`p`** | Paste yanked/cut files into current directory |
| **Delete / Trash** | **`d`** | Move file to trash |
| **Incremental Search** | **`/`** | Type to filter files in current folder |
| **Toggle Hidden Files** | **`.`** | Show/hide dotfiles (`.git`, `.config`) |
| **Quit & `cd`** | **`q`** | Quit back to shell at your currently highlighted folder |

---

### ✍️ 3. Helix: Modal Code & Note Editing

Launch via: `hx filename` or `hx .` *(opens current folder)*.

#### The Core Mental Model: Selection → Action
Select what you want to touch first, then execute the command on it.

| Purpose | Shortcut | What it does |
| :--- | :--- | :--- |
| **Fuzzy File Picker** | **`Space f`** | Instant search file by name across the entire project |
| **Global Text Search** | **`Space /`** | Search text inside all files (uses `ripgrep` internally) |
| **Buffer Switcher** | **`Space b`** | Switch between currently open files |
| **Select Word** | **`w`** | Highlights next word forward |
| **Select Line** | **`x`** | Highlights current line |
| **Delete Selection** | **`d`** | Deletes whatever is currently highlighted |
| **Change Selection** | **`c`** | Deletes highlighted text and enters **Insert Mode** |
| **Insert Before / After** | **`i`** / **`a`** | Start typing before cursor / after cursor |
| **Return to Normal Mode** | **`Esc`** | Exit Insert Mode |
| **Save File** | **`:w`** + Enter | Save buffer |
| **Save & Quit** | **`:wq`** + Enter | Save and exit back to shell/Yazi |
| **Quit without saving** | **`:q!`** + Enter | Force discard changes and exit |
| **Built-in Tutor** | `hx --tutor` | 15-minute interactive tutorial on motions |

---

### 🐙 4. Lazygit: Keyboard Git Interface

Launch via: `lazygit` (or alias `lg` inside WSL).

| Action | Shortcut | Description |
| :--- | :--- | :--- |
| **Switch Panels (1–5)** | **`1` / `2` / `3` / `4`** or **`[` / `]`** | 1: Files, 2: Branches, 3: Commits, 4: Stash, 5: Diff |
| **Stage File / Hunk** | **`Space`** | In panel 1: stages file. In diff pane: **stages specific hunk or line!** |
| **Edit File in Helix** | **`e`** | Opens the highlighted file directly in Helix |
| **Commit Staged** | **`c`** | Opens commit dialog, type message and press Enter |
| **Push to Remote** | **`P`** (`Shift + p`) | Pushes commits to GitHub |
| **Pull from Remote** | **`p`** | Pulls latest changes |
| **Interactive Rebase** | **`i`** | In panel 3 (Commits): start interactive rebase on branch |
| **Cheat Sheet** | **`?`** | Contextual cheat sheet for the active panel |
| **Quit** | **`q`** | Exit back to shell |

---

### 🚀 5. Command Line Quality-of-Life Toolbelt

Available everywhere in your terminal:

- **Smart Directory Jump**:
  - `z notes` ➔ Jumps straight to `D:\notes`.
  - `zi` ➔ Interactive fuzzy list of frequented directories.
- **Modern Directory Listings**:
  - `ls` ➔ Colorful files with icons, folders at top (`eza`).
  - `ll` ➔ Detailed list with Git flags, permissions, and exact sizes.
  - `tree` ➔ Visual tree directory structure.
- **Syntax-Highlighted File Viewer**:
  - `cat filename` (uses `bat`) ➔ Syntax highlighting, line numbers, and clean scrolling via `less`.
- **Search Across Hard Drive**:
  - `rg "search_term"` ➔ Instant recursive code search.
  - `fd "filename"` ➔ Instant fuzzy file finder.

---

### 🔄 6. How to Keep Dotfiles in Sync

Because your configurations are tracked inside `~/dotfiles`:

Whenever you change a keymap, alias, or theme:

```powershell
cd ~/dotfiles
git status
git commit -am "chore: tweak keymaps"
git push
```

On any other machine, simply run:

```bash
cd ~/dotfiles
git pull
```

The symlinks automatically apply your changes across the entire OS without copying files back and forth.
