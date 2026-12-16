#!/usr/bin/env bash
set -euo pipefail

# Install dotfile configuration by backing up existing files/directories before
# linking this repository's files into their target locations.

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SUFFIX="${BACKUP_SUFFIX:-back_$(date +%Y%m%d%H%M%S)}"
NVIM_CONFIG_SOURCE="${NVIM_CONFIG_SOURCE:-config/nvim}"

log() {
  printf '[dotfile] %s\n' "$*"
}

ensure_parent_dir() {
  mkdir -p "$(dirname "$1")"
}

backup_target() {
  local target="$1"

  if [ ! -e "$target" ] && [ ! -L "$target" ]; then
    return
  fi

  local backup="${target}_${BACKUP_SUFFIX}"
  local index=1
  while [ -e "$backup" ] || [ -L "$backup" ]; do
    backup="${target}_${BACKUP_SUFFIX}_${index}"
    index=$((index + 1))
  done

  log "Backing up $target -> $backup"
  mv "$target" "$backup"
}

link_path() {
  local source="$1"
  local target="$2"

  if [ ! -e "$source" ] && [ ! -L "$source" ]; then
    log "Missing source: $source"
    return 1
  fi

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    log "Already linked: $target -> $source"
    return
  fi

  ensure_parent_dir "$target"
  backup_target "$target"
  log "Linking $target -> $source"
  ln -s "$source" "$target"
}

# ensure_pkg <cmd> <pkg>: install pkg via the platform package manager if cmd is missing
ensure_pkg() {
  local cmd="$1" pkg="$2" sudo=""
  command -v "$cmd" >/dev/null 2>&1 && return 0
  [ "$(id -u)" -ne 0 ] && sudo="sudo"
  log "Installing $pkg"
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

clone_repo() {
  local repo="$1"
  local target="$2"

  if [ -e "$target" ] || [ -L "$target" ]; then
    backup_target "$target"
  fi

  ensure_parent_dir "$target"
  log "Cloning $repo -> $target"
  git clone --depth 1 "$repo" "$target"
}

install_oh_my_zsh_plugins() {
  local custom_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

  clone_repo "https://github.com/romkatv/powerlevel10k.git" "$custom_dir/themes/powerlevel10k"
  clone_repo "https://github.com/zsh-users/zsh-autosuggestions.git" "$custom_dir/plugins/zsh-autosuggestions"
  clone_repo "https://github.com/zdharma-continuum/fast-syntax-highlighting.git" "$custom_dir/plugins/fast-syntax-highlighting"
  clone_repo "https://github.com/zsh-users/zsh-completions.git" "$custom_dir/plugins/zsh-completions"
  clone_repo "https://github.com/TamCore/autoupdate-oh-my-zsh-plugins.git" "$custom_dir/plugins/autoupdate"
}

install_zsh() {
  log "Installing zsh configuration"
  ensure_pkg git git
  ensure_pkg fzf fzf
  clone_repo "https://github.com/ohmyzsh/ohmyzsh.git" "$HOME/.oh-my-zsh"
  install_oh_my_zsh_plugins
  link_path "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
  link_path "$DOTFILES_DIR/p10k.zsh" "$HOME/.p10k.zsh"
}

install_tmux() {
  log "Installing tmux configuration"
  ensure_pkg git git
  ensure_pkg tmux tmux
  # tmux-yank needs a clipboard tool; macOS has pbcopy built in
  [ "$(uname -s)" = "Darwin" ] || ensure_pkg xclip xclip
  clone_repo "https://github.com/tmux-plugins/tpm.git" "$HOME/.tmux/plugins/tpm"
  link_path "$DOTFILES_DIR/tmux.conf" "$HOME/.tmux.conf"
  log "Installing tmux plugins"
  "$HOME/.tmux/plugins/tpm/bin/install_plugins"
}

install_nvim() {
  log "Installing Neovim configuration"
  link_path "$DOTFILES_DIR/$NVIM_CONFIG_SOURCE" "$HOME/.config/nvim"
}

install_kitty() {
  log "Installing kitty configuration"
  link_path "$DOTFILES_DIR/config/kitty" "$HOME/.config/kitty"
}

install_lazygit() {
  log "Installing lazygit configuration"
  link_path "$DOTFILES_DIR/config/jesseduffield/lazygit" "$HOME/.config/jesseduffield/lazygit"
}

install_asdf_tool_versions() {
  log "Installing asdf tool versions"
  link_path "$DOTFILES_DIR/tool-versions" "$HOME/.tool-versions"
}

install_legacy_files() {
  log "Installing legacy terminal/vim files"
  link_path "$DOTFILES_DIR/vimrc" "$HOME/.vimrc"
  link_path "$DOTFILES_DIR/Xresources" "$HOME/.Xresources"
}

install_tofuenv() {
  log "Installing tofuenv"
  if [ "$(uname -s)" = "Darwin" ]; then
    ensure_pkg tofuenv tofuenv
  else
    # shortcut: clone only, PATH is set in zshrc via ~/.tofuenv/bin
    ensure_pkg git git
    [ -d "$HOME/.tofuenv" ] || clone_repo "https://github.com/tofuutils/tofuenv.git" "$HOME/.tofuenv"
  fi
}

install_prereqs() {
  log "Installing prerequisites"
  # "cmd:package": cmd is checked on PATH, package is the brew/apt/dnf/pacman/apk name
  local item
  for item in git:git zsh:zsh tmux:tmux nvim:neovim fzf:fzf rg:ripgrep fd:fd \
    lazygit:lazygit kubectl:kubernetes-cli kubectx:kubectx asdf:asdf; do
    # subshell so one unavailable package (e.g. lazygit on apt) warns instead of aborting
    (ensure_pkg "${item%%:*}" "${item#*:}") || log "Skipped ${item%%:*}, install it manually"
  done
}

install_bin() {
  log "Installing custom scripts"
  link_path "$DOTFILES_DIR/bin" "$HOME/bin"
}

install_all() {
  install_prereqs
  install_zsh
  install_tmux
  install_nvim
  install_kitty
  install_lazygit
  install_asdf_tool_versions
  install_bin
  install_tofuenv
  install_legacy_files
}

usage() {
  cat <<EOF
Usage: ./install.sh <command>

Commands:
  all       Install every supported component
  prereq    Install required tools (git, zsh, tmux, neovim, fzf, ripgrep, fd, lazygit, kubectl, kubectx, asdf)
  zsh       Install zsh, oh-my-zsh, theme, plugins, and zsh config
  tmux      Install tmux plugin manager and tmux config
  nvim      Link Neovim config to ~/.config/nvim
  kitty     Link kitty config
  lazygit   Link lazygit config
  asdf      Link asdf .tool-versions
  bin       Link custom scripts to ~/bin
  tofuenv   Install tofuenv (OpenTofu version manager)
  legacy    Link legacy .vimrc and .Xresources
  help      Show this usage manual

Environment:
  BACKUP_SUFFIX        Backup suffix. Default: back_YYYYmmddHHMMSS
  NVIM_CONFIG_SOURCE   Repo-relative Neovim config. Default: config/nvim

Examples:
  ./install.sh
  ./install.sh all
  ./install.sh nvim
EOF
}

main() {
  if [ "$#" -eq 0 ]; then
    usage
    return 0
  fi

  local command="$1"

  case "$command" in
    all) install_all ;;
    prereq) install_prereqs ;;
    zsh) install_zsh ;;
    tmux) install_tmux ;;
    nvim) install_nvim ;;
    kitty) install_kitty ;;
    lazygit) install_lazygit ;;
    asdf) install_asdf_tool_versions ;;
    bin) install_bin ;;
    tofuenv) install_tofuenv ;;
    legacy) install_legacy_files ;;
    -h|--help|help) usage ;;
    *)
      usage
      return 1
      ;;
  esac
}

main "$@"
