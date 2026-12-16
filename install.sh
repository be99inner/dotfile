#!/usr/bin/env bash
# The script to install dotfile configuration
set -euo pipefail

DOTFILE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# backup_file <path>: move existing path (not a symlink to us) to <path>_back
backup_path() {
    local target="$1"
    if [ -e "$target" ] || [ -L "$target" ]; then
        echo "Found the old configuration: $target"
        echo "Backup the old configuration..."
        rm -rf "${target}_back"
        mv "$target" "${target}_back"
    else
        echo "Don't found the old configuration: $target"
        echo "Backup configuration is skipped!!!"
    fi
}

install_zsh() {
    echo "Install zsh..."
    echo "Cleanup oh-my-zsh..."
    rm -rf "$HOME/.oh-my-zsh"
    echo "Install oh-my-zsh..."
    git clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
    echo "Install p10k theme and custom plugins..."
    local custom="$HOME/.oh-my-zsh/custom"
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$custom/themes/powerlevel10k"
    git clone --depth=1 https://github.com/TamCore/autoupdate-oh-my-zsh-plugins "$custom/plugins/autoupdate"
    git clone --depth=1 https://github.com/zdharma-continuum/fast-syntax-highlighting "$custom/plugins/fast-syntax-highlighting"
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$custom/plugins/zsh-autosuggestions"
    git clone --depth=1 https://github.com/zsh-users/zsh-completions "$custom/plugins/zsh-completions"
    ensure_pkg fzf fzf
    echo "Checking the old configuration file for zsh..."
    backup_path "$HOME/.zshrc"
    echo "Checking the old configuration file for p10k..."
    backup_path "$HOME/.p10k.zsh"
    echo "Install zsh configuration files..."
    ln -sf "$DOTFILE_DIR/zshrc" "$HOME/.zshrc"
    echo "Install p10k configuration files..."
    ln -sf "$DOTFILE_DIR/p10k.zsh" "$HOME/.p10k.zsh"
}

# ensure_pkg <cmd> <pkg>: install pkg via the platform package manager if cmd is missing
ensure_pkg() {
    local cmd="$1" pkg="$2" sudo=""
    command -v "$cmd" >/dev/null 2>&1 && return 0
    [ "$(id -u)" -ne 0 ] && sudo="sudo"
    echo "Install $pkg..."
    if [ "$(uname -s)" = "Darwin" ]; then
        command -v brew >/dev/null 2>&1 || { echo "Homebrew not found, install it from https://brew.sh first" >&2; exit 1; }
        brew install "$pkg"
    elif command -v apt-get >/dev/null 2>&1; then
        $sudo apt-get update && $sudo apt-get install -y "$pkg"
    elif command -v dnf >/dev/null 2>&1; then
        $sudo dnf install -y "$pkg"
    elif command -v pacman >/dev/null 2>&1; then
        $sudo pacman -S --noconfirm "$pkg"
    elif command -v apk >/dev/null 2>&1; then
        $sudo apk add "$pkg"
    else
        echo "No supported package manager, install $pkg manually" >&2
        exit 1
    fi
}

install_tmux() {
    echo "Install tmux configuration..."
    ensure_pkg git git
    ensure_pkg tmux tmux
    # tmux-yank needs a clipboard tool; macOS has pbcopy built in
    [ "$(uname -s)" = "Darwin" ] || ensure_pkg xclip xclip
    echo "Checking the old configuration file..."
    backup_path "$HOME/.tmux.conf"
    echo "Cleanup the old package directory..."
    rm -rf "$HOME/.tmux"
    echo "Install tmux tpm..."
    git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    echo "Install tmux configuration files..."
    ln -sf "$DOTFILE_DIR/tmux.conf" "$HOME/.tmux.conf"
    echo "Install tmux plugins..."
    "$HOME/.tmux/plugins/tpm/bin/install_plugins"
}

install_nvim() {
    echo "Install Neovim configuration..."
    echo "Checking the old configuration folder..."
    mkdir -p "$HOME/.config"
    backup_path "$HOME/.config/nvim"
    echo "Install Neovim configuration..."
    ln -sfn "$DOTFILE_DIR/config/nvim" "$HOME/.config/nvim"
}

main() {
    if [ "$#" -eq 0 ]; then
        set -- zsh tmux nvim
    fi
    for target in "$@"; do
        case "$target" in
            zsh|tmux|nvim) "install_$target" ;;
            *) echo "Unknown target: $target (use: zsh tmux nvim)" >&2; exit 1 ;;
        esac
    done
}

main "$@"
