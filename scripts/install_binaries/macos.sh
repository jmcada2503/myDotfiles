#!/bin/bash
# Installs everything the dotfiles rely on (macOS + Homebrew). Safe to re-run.
# Usage: macos.sh [--with-keyboard]   (also runs corne_keyboard/install_dependencies.sh)
set -uo pipefail

DOTFILES="$(cd "$(dirname "$0")/../.." && pwd)"

if ! command -v brew >/dev/null; then
    echo "Homebrew is required: https://brew.sh" >&2
    exit 1
fi

# --- CLI tools ---
# zsh:    lsd, bat, fzf, ripgrep, mise, pyenv, nvm, zsh-autosuggestions, zsh-syntax-highlighting, go, deno, fastfetch
# nvim:   neovim, tree-sitter-cli (treesitter), ripgrep/fd (telescope), deno (peek.nvim build), git, make (telescope-fzf-native)
# tmux:   tmux, fzf (sessionizer, session picker), mosh
# claude: jq (hooks), gh
# misc:   yazi (y function)
brew install                    \
    git                         \
    gh                          \
    jq                          \
    make                        \
    neovim                      \
    tmux                        \
    fzf                         \
    ripgrep                     \
    fd                          \
    lsd                         \
    bat                         \
    yazi                        \
    mosh                        \
    fastfetch                   \
    mise                        \
    pyenv                       \
    nvm                         \
    go                          \
    deno                        \
    tree-sitter-cli             \
    zsh-autosuggestions         \
    zsh-syntax-highlighting

# --- GUI apps (casks) ---
brew install --cask kitty
brew install --cask nikitabobko/tap/aerospace   # window manager (aerospace.toml)
brew install --cask claude-code

# --- Claude Code notification hook: native alerts with click-through (optional; hook skips it if missing) ---
if ! command -v alerter >/dev/null; then
    brew install vjeantet/tap/alerter || echo "WARN: alerter not installed; notify.sh will skip click-through alerts" >&2
fi

# --- tmux-resurrect (sourced by .tmux.conf from ~/tmux-resurrect) ---
[ -d "$HOME/tmux-resurrect" ] || git clone https://github.com/tmux-plugins/tmux-resurrect "$HOME/tmux-resurrect"

# --- vim: Vundle (plugins declared in vim/.vimrc) ---
[ -d "$HOME/.vim/bundle/Vundle.vim" ] || git clone https://github.com/VundleVim/Vundle.vim.git "$HOME/.vim/bundle/Vundle.vim"
if [ -f "$HOME/.vimrc" ]; then
    vim +PluginInstall +qall </dev/null || echo "WARN: vim PluginInstall failed (run after create_symlinks)" >&2
fi

# --- Neovim plugins (needs ~/nvim symlink + XDG_CONFIG_HOME=$HOME, see create_symlinks) ---
# LSP servers (svelte, eslint, pyright, lua_ls) are installed by mason on first launch.
if [ -d "$HOME/nvim" ]; then
    XDG_CONFIG_HOME="$HOME" nvim --headless "+Lazy! sync" +qa || echo "WARN: Lazy sync failed" >&2
else
    echo "NOTE: run scripts/create_symlinks/macos.sh, then open nvim once to install plugins." >&2
fi

if [ "${1:-}" = "--with-keyboard" ]; then
    "$DOTFILES/corne_keyboard/install_dependencies.sh"
fi
