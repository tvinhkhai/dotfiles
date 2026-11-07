$env:EDITOR = "hx"
$env:VISUAL = "hx"
$env:TERM = "xterm-256color"

# Official Microsoft fix: force wsl.exe to output standard UTF-8 (no null bytes, no extra newlines)
$env:WSL_UTF8 = "1"

# Starship & Zoxide
Invoke-Expression (&starship init powershell)
Invoke-Expression (& { (zoxide init powershell | Out-String) })

# Modern CLI Aliases
Set-Alias -Name cat -Value bat -Option AllScope
function ls { eza --icons --group-directories-first $args }
function ll { eza -lh --icons --git $args }
function la { eza -lah --icons --git $args }
function tree { eza --tree --level=2 --icons $args }

# Syncing Shell Directory with Yazi
function y {
    $tmp = [System.IO.Path]::GetTempFileName()
    yazi $args --cwd-file="$tmp"
    $cwd = Get-Content -Path $tmp
    if (-not [String]::IsNullOrEmpty($cwd) -and $cwd -ne $PWD.Path) {
        Set-Location -Path $cwd
    }
    Remove-Item -Path $tmp
}

# UTF-8 & Less configuration
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$env:LESSCHARSET = "utf-8"
$env:LESS = "-R"
