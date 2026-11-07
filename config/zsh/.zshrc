    # 1. Environment & Default Editor
    export EDITOR="hx"
    export VISUAL="hx"

    # 2. Add local binaries (Cargo & Zoxide) to PATH
    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

    # 3. History Settings
    HISTFILE=~/.zsh_history
    HISTSIZE=10000
    SAVEHIST=10000
    setopt SHARE_HISTORY
    setopt HIST_IGNORE_DUPS

    # 4. Plugins (Autosuggestions & Syntax Highlighting)
    source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
    source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

    # 5. Modern CLI Aliases (WSL / Linux)
    if command -v eza &> /dev/null; then
        alias ls="eza --icons --group-directories-first"
        alias ll="eza -lh --icons --git"
        alias la="eza -lah --icons --git"
        alias tree="eza --tree --level=2 --icons"
    fi
    if command -v bat &> /dev/null; then
        alias cat="bat --paging=never"
    fi
    alias lg="lazygit"

    # 6. Shell Integrations (Zoxide & Starship)
    eval "$(zoxide init zsh)"
    eval "$(starship init zsh)"
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

    # Yazi shell wrapper: 'y' to browse and cd on exit
    function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
            builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
    }
export COLORTERM=truecolor
