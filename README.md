# Tux Dotfile

Personal dotfiles, stored in git and linked into `$HOME` by `install.sh`.

## Contents

| Path | Linked to | Notes |
| --- | --- | --- |
| `zshrc`, `p10k.zsh` | `~/.zshrc`, `~/.p10k.zsh` | oh-my-zsh with powerlevel10k |
| `tmux.conf` | `~/.tmux.conf` | Prefix is `C-a`. Plugins come from tpm |
| `config/nvim` | `~/.config/nvim` | Neovim (lazy.nvim). `NVIM_CONFIG_SOURCE` picks another config dir |
| `config/kitty` | `~/.config/kitty` | kitty terminal |
| `config/jesseduffield/lazygit` | `~/.config/jesseduffield/lazygit` | lazygit |
| `tool-versions` | `~/.tool-versions` | asdf global versions |
| `bin` | `~/bin` | Custom scripts. `zshrc` already puts `~/bin` on `PATH` |
| `vimrc`, `Xresources` | `~/.vimrc`, `~/.Xresources` | Legacy |

## Prerequisites

`./install.sh prereq` installs these with the system package manager
(Homebrew on macOS, apt, dnf, pacman or apk on Linux):

- git, zsh, tmux
- neovim, ripgrep, fd
- fzf, lazygit
- kubectl, kubectx
- asdf

On macOS, install [Homebrew](https://brew.sh) first. The script stops with a
message if `brew` is missing. On Linux, packages that your distribution does
not ship (for example lazygit on apt) are skipped with a warning. Install them
by hand.

## Installation

```bash
git clone https://github.com/be99inner/dotfile.git ~/workspace/github.com/be99inner/dotfile
cd ~/workspace/github.com/be99inner/dotfile
./install.sh all
```

`./install.sh` with no argument prints usage. Run a single part with:

| Command | Does |
| --- | --- |
| `all` | Runs everything below |
| `prereq` | Installs the prerequisite tools |
| `zsh` | oh-my-zsh, powerlevel10k, custom plugins, links zsh config |
| `tmux` | tpm, links tmux config, installs tmux plugins |
| `nvim` | Links Neovim config |
| `kitty` | Links kitty config |
| `lazygit` | Links lazygit config |
| `asdf` | Links `~/.tool-versions` |
| `bin` | Links `bin/` to `~/bin` |
| `tofuenv` | Installs tofuenv (OpenTofu version manager) |
| `legacy` | Links `.vimrc` and `.Xresources` |

An existing file or directory at a target is moved to
`<target>_back_<YYYYmmddHHMMSS>` before linking. Set `BACKUP_SUFFIX` to change
the suffix. A target that already links to this repo is left alone.

## ZSH

Uses oh-my-zsh with the `powerlevel10k` theme. The installer clones these
custom plugins into `~/.oh-my-zsh/custom`:

- `zsh-autosuggestions`
- `fast-syntax-highlighting`
- `zsh-completions`
- `autoupdate`

**Note:** when you add a plugin to `zshrc`, remove `~/.zcompdump*` so oh-my-zsh
rebuilds its completion cache.

## tmux

The prefix is `C-a` locally. Over SSH (`$SSH_CONNECTION` set) tmux keeps the
default `C-b`, so a remote tmux nested in the local one gets its own prefix.
Locally, `C-a C-a` sends a literal `C-a`. Plugins are listed in `tmux.conf` and managed by
[tpm](https://github.com/tmux-plugins/tpm): `prefix + I` installs, `prefix + U`
updates, and `prefix + alt + u` removes plugins that are no longer listed.

## OpenTofu

[tofuenv](https://github.com/tofuutils/tofuenv) manages OpenTofu versions.

```bash
./install.sh tofuenv
tofuenv install latest
tofuenv use latest
```

The `tf*` aliases and the oh-my-zsh `terraform` plugin still call `terraform`.

## References

- Another way to manage dotfiles, with a bare repo: [Atlassian Docs](https://www.atlassian.com/git/tutorials/dotfiles)
