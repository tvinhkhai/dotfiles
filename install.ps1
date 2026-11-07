# ==============================================================================
# 🚀 Fresh Windows Machine Terminal Workflow Bootstrap Script
# ==============================================================================
# Usage on any fresh PC:
#   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
#   git clone git@github.com:tvinhkhai/dotfiles.git ~/dotfiles
#   ~/dotfiles/install.ps1
# ==============================================================================
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"

Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " 🚀 Starting Personal Developer Workstation Provisioning... " -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan

# 1. Base GUI Applications via Winget
Write-Host "`n📦 [1/5] Checking Windows Terminal..." -ForegroundColor Yellow
if (!(Get-Command wt.exe -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Windows Terminal via Winget..." -ForegroundColor Gray
    winget install --id Microsoft.WindowsTerminal -e --silent --accept-package-agreements --accept-source-agreements
}

# 2. Scoop Installation
Write-Host "`n📦 [2/5] Checking Scoop Package Manager..." -ForegroundColor Yellow
if (!(Get-Command scoop -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Scoop in user space..." -ForegroundColor Gray
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
}

# 3. Add Essential Scoop Buckets & Install CLI Toolbelt
Write-Host "`n⚡ [3/5] Installing Modern CLI Toolbelt & Nerd Font..." -ForegroundColor Yellow
scoop bucket add extras 2>$null
scoop bucket add nerd-fonts 2>$null

$packages = @(
    "nerd-fonts/JetBrainsMono-NF",
    "helix",
    "lazygit",
    "yazi",
    "starship",
    "zoxide",
    "ripgrep",
    "fd",
    "fzf",
    "bat",
    "eza",
    "less"
)

foreach ($pkg in $packages) {
    Write-Host "Installing $pkg..." -ForegroundColor Gray
    scoop install $pkg
}

# 4. Install Herdr Agent Multiplexer
Write-Host "`n🤖 [4/5] Checking Herdr Multiplexer..." -ForegroundColor Yellow
if (!(Get-Command herdr -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Herdr..." -ForegroundColor Gray
    powershell -ExecutionPolicy Bypass -c "irm https://herdr.dev/install.ps1 | iex"
}

# 5. Link Configurations via Symlinks
Write-Host "`n🔗 [5/5] Symlinking Configurations from Dotfiles..." -ForegroundColor Yellow
$dotDir = "$PSScriptRoot\config"

function Ensure-Symlink {
    param (
        [string]$TargetFile,
        [string]$SourceFile
    )
    $parent = Split-Path -Path $TargetFile -Parent
    if (!(Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    if (Test-Path $TargetFile) { Remove-Item -Path $TargetFile -Force }
    New-Item -ItemType SymbolicLink -Path $TargetFile -Target $SourceFile -Force | Out-Null
    Write-Host "Linked: $TargetFile -> $SourceFile" -ForegroundColor Green
}

# Helix
Ensure-Symlink -TargetFile "$env:APPDATA\helix\config.toml" -SourceFile "$dotDir\helix\config.toml"

# Yazi
Ensure-Symlink -TargetFile "$env:APPDATA\yazi\config\yazi.toml" -SourceFile "$dotDir\yazi\yazi.toml"
Ensure-Symlink -TargetFile "$env:APPDATA\yazi\config\theme.toml" -SourceFile "$dotDir\yazi\theme.toml"

# Lazygit
Ensure-Symlink -TargetFile "$env:LOCALAPPDATA\lazygit\config.yml" -SourceFile "$dotDir\lazygit\config.yml"

# Herdr
Ensure-Symlink -TargetFile "$env:APPDATA\herdr\config.toml" -SourceFile "$dotDir\herdr\config.toml"

# PowerShell Profile
Ensure-Symlink -TargetFile "$PROFILE" -SourceFile "$dotDir\powershell\Microsoft.PowerShell_profile.ps1"

Write-Host "`n✨ Dotfiles Setup Complete! Restart your terminal to enjoy." -ForegroundColor Cyan
