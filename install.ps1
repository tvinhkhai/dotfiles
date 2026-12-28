# ==============================================================================
# Fresh Windows Machine Terminal Workflow Bootstrap Script
# ==============================================================================
# Usage:
#   ~/dotfiles/install.ps1                  # Full setup + safe symlink backup
#   ~/dotfiles/install.ps1 -LinksOnly       # Only manage symlinks (skip installs)
#   ~/dotfiles/install.ps1 -Tools helix,yazi
#   ~/dotfiles/install.ps1 -DryRun          # Preview changes without modifying
#   ~/dotfiles/install.ps1 -Force           # Overwrite existing files / link even if tool missing
# ==============================================================================
[CmdletBinding()]
param(
    [switch]$LinksOnly,
    [string[]]$Tools,
    [switch]$Force,
    [switch]$DryRun
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"

Write-Host "===========================================================" -ForegroundColor Cyan
Write-Host " Starting Personal Developer Workstation Provisioning... " -ForegroundColor Cyan
Write-Host "===========================================================" -ForegroundColor Cyan

# Normalize -Tools if passed as comma-separated string
$SelectedTools = @()
if ($Tools) {
    $SelectedTools = $Tools | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ }
}

function Should-ProcessTool {
    param([string]$ToolName)
    if ($SelectedTools.Count -eq 0) { return $true }
    return $SelectedTools -contains $ToolName.ToLower()
}

if (-not $LinksOnly) {
    # 1. Base GUI Applications via Winget
    Write-Host "`n[1/5] Checking Windows Terminal..." -ForegroundColor Yellow
    if (!(Get-Command wt.exe -ErrorAction SilentlyContinue)) {
        if ($DryRun) {
            Write-Host "[DRY-RUN] Would install Microsoft.WindowsTerminal via winget" -ForegroundColor DarkGray
        } else {
            Write-Host "Installing Windows Terminal via Winget..." -ForegroundColor Gray
            winget install --id Microsoft.WindowsTerminal -e --silent --accept-package-agreements --accept-source-agreements
        }
    }

    # 2. Scoop Installation
    Write-Host "`n[2/5] Checking Scoop Package Manager..." -ForegroundColor Yellow
    if (!(Get-Command scoop -ErrorAction SilentlyContinue)) {
        if ($DryRun) {
            Write-Host "[DRY-RUN] Would install Scoop" -ForegroundColor DarkGray
        } else {
            Write-Host "Installing Scoop in user space..." -ForegroundColor Gray
            Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
            Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
        }
    }

    # 3. Add Essential Scoop Buckets & Install CLI Toolbelt
    Write-Host "`n[3/5] Installing Modern CLI Toolbelt & Nerd Font..." -ForegroundColor Yellow
    $packages = @(
        @{ Tool = "font";     Pkg = "nerd-fonts/JetBrainsMono-NF" },
        @{ Tool = "helix";    Pkg = "helix" },
        @{ Tool = "lazygit";  Pkg = "lazygit" },
        @{ Tool = "yazi";     Pkg = "yazi" },
        @{ Tool = "starship"; Pkg = "starship" },
        @{ Tool = "zoxide";   Pkg = "zoxide" },
        @{ Tool = "ripgrep";  Pkg = "ripgrep" },
        @{ Tool = "fd";       Pkg = "fd" },
        @{ Tool = "fzf";      Pkg = "fzf" },
        @{ Tool = "bat";      Pkg = "bat" },
        @{ Tool = "eza";      Pkg = "eza" },
        @{ Tool = "less";     Pkg = "less" }
    )

    if (-not $DryRun) {
        scoop bucket add extras 2>$null
        scoop bucket add nerd-fonts 2>$null
    }

    foreach ($entry in $packages) {
        if (-not (Should-ProcessTool $entry.Tool)) { continue }
        if ($DryRun) {
            Write-Host "[DRY-RUN] Would run: scoop install $($entry.Pkg)" -ForegroundColor DarkGray
        } else {
            Write-Host "Installing $($entry.Pkg)..." -ForegroundColor Gray
            scoop install $entry.Pkg
        }
    }

    # 4. Install Herdr Agent Multiplexer
    if (Should-ProcessTool "herdr") {
        Write-Host "`n[4/5] Checking Herdr Multiplexer..." -ForegroundColor Yellow
        if (!(Get-Command herdr -ErrorAction SilentlyContinue)) {
            if ($DryRun) {
                Write-Host "[DRY-RUN] Would install Herdr" -ForegroundColor DarkGray
            } else {
                Write-Host "Installing Herdr..." -ForegroundColor Gray
                powershell -ExecutionPolicy Bypass -c "irm https://herdr.dev/install.ps1 | iex"
            }
        }
    }
} else {
    Write-Host "`n[LinksOnly] Skipping package installation." -ForegroundColor Yellow
}

# 5. Declarative Config Symlinks
Write-Host "`n[5/5] Symlinking Configurations from Dotfiles..." -ForegroundColor Yellow
$dotDir = Join-Path $PSScriptRoot "config"
$docsDir = [Environment]::GetFolderPath("MyDocuments")
$pwshProfile = Join-Path $docsDir "PowerShell\Microsoft.PowerShell_profile.ps1"

$configLinks = @(
    @{ Tool = "helix";      Cmd = "hx";      Source = "helix\config.toml";                            Target = "$env:APPDATA\helix\config.toml" },
    @{ Tool = "yazi";       Cmd = "yazi";    Source = "yazi\yazi.toml";                               Target = "$env:APPDATA\yazi\config\yazi.toml" },
    @{ Tool = "yazi";       Cmd = "yazi";    Source = "yazi\theme.toml";                              Target = "$env:APPDATA\yazi\config\theme.toml" },
    @{ Tool = "lazygit";    Cmd = "lazygit"; Source = "lazygit\config.yml";                           Target = "$env:LOCALAPPDATA\lazygit\config.yml" },
    @{ Tool = "herdr";      Cmd = "herdr";   Source = "herdr\config.toml";                            Target = "$env:APPDATA\herdr\config.toml" },
    @{ Tool = "powershell"; Cmd = "pwsh";    Source = "powershell\Microsoft.PowerShell_profile.ps1";  Target = $pwshProfile }
)

function Ensure-Symlink {
    param (
        [string]$Tool,
        [string]$Cmd,
        [string]$TargetFile,
        [string]$SourceFile
    )

    if (-not (Test-Path $SourceFile)) {
        Write-Host "[SKIP] ($Tool) Source missing in repo: $SourceFile" -ForegroundColor DarkYellow
        return
    }

    if ($Cmd -and (-not (Get-Command $Cmd -ErrorAction SilentlyContinue)) -and (-not $Force)) {
        Write-Host "[SKIP] ($Tool) Command '$Cmd' not found (use -Force to link anyway)" -ForegroundColor DarkYellow
        return
    }

    $resolvedSource = (Resolve-Path $SourceFile).Path

    if (Test-Path $TargetFile) {
        $existing = Get-Item $TargetFile -Force
        if ($existing.LinkType -eq "SymbolicLink") {
            $existingTarget = $existing.Target | Select-Object -First 1
            if ($existingTarget -eq $resolvedSource) {
                Write-Host "[OK]   ($Tool) Already linked: $TargetFile" -ForegroundColor DarkGreen
                return
            }
            if ($DryRun) {
                Write-Host "[DRY-RUN] ($Tool) Would update symlink: $TargetFile -> $resolvedSource (was: $existingTarget)" -ForegroundColor DarkGray
                return
            }
            Remove-Item -Path $TargetFile -Force
        } else {
            if ($Force) {
                if ($DryRun) {
                    Write-Host "[DRY-RUN] ($Tool) Would overwrite existing file: $TargetFile -> $resolvedSource" -ForegroundColor DarkGray
                    return
                }
                Remove-Item -Path $TargetFile -Force
            } else {
                $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                $backupPath = "$TargetFile.bak.$stamp"
                if ($DryRun) {
                    Write-Host "[DRY-RUN] ($Tool) Would back up $TargetFile -> $backupPath and link -> $resolvedSource" -ForegroundColor DarkGray
                    return
                }
                Move-Item -Path $TargetFile -Destination $backupPath -Force
                Write-Host "[BACKUP] ($Tool) Moved existing file to $backupPath" -ForegroundColor Yellow
            }
        }
    } else {
        if ($DryRun) {
            Write-Host "[DRY-RUN] ($Tool) Would link: $TargetFile -> $resolvedSource" -ForegroundColor DarkGray
            return
        }
    }

    $parent = Split-Path -Path $TargetFile -Parent
    if (!(Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    try {
        New-Item -ItemType SymbolicLink -Path $TargetFile -Target $resolvedSource -Force | Out-Null
        Write-Host "[LINK] ($Tool) $TargetFile -> $resolvedSource" -ForegroundColor Green
    } catch {
        if ($backupPath -and (Test-Path $backupPath) -and !(Test-Path $TargetFile)) {
            Move-Item -Path $backupPath -Destination $TargetFile -Force
            Write-Host "[RESTORE] ($Tool) Restored $TargetFile from backup after symlink failure." -ForegroundColor Yellow
        }
        Write-Host "[FAIL] ($Tool) Could not create symlink at $TargetFile. Enable Windows Developer Mode or run as Administrator. Error: $($_.Exception.Message)" -ForegroundColor Red
        throw
    }
}

foreach ($link in $configLinks) {
    if (-not (Should-ProcessTool $link.Tool)) { continue }
    $srcPath = Join-Path $dotDir $link.Source
    Ensure-Symlink -Tool $link.Tool -Cmd $link.Cmd -TargetFile $link.Target -SourceFile $srcPath
}

Write-Host "`nDotfiles Setup Complete! Restart your terminal to enjoy." -ForegroundColor Cyan
