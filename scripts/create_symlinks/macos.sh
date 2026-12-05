#!/bin/bash
# Symlinks every config in ~/.dotfiles to where its program reads it. Safe to re-run.
# An existing real file/dir at the destination is moved to <dest>.bak.<timestamp> first.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")/../.." && pwd)"
STAMP="$(date +%Y%m%d%H%M%S)"

# link <source-relative-to-dotfiles> <destination>
link() {
    local src="$DOTFILES/$1" dst="$2"
    if [ ! -e "$src" ]; then
        echo "skip (missing source): $1" >&2
        return
    fi
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        mv "$dst" "$dst.bak.$STAMP"
        echo "backed up: $dst -> $dst.bak.$STAMP"
    fi
    # -sfn: replace existing links and don't follow a link to a dir (avoids nested links on re-run)
    ln -sfn "$src" "$dst"
    echo "linked: $dst -> $src"
}

# Shell / terminal
link zsh/macos/.zshrc                   ~/.zshrc
link tmux/.tmux.conf                    ~/.tmux.conf
link kitty                              ~/.config/kitty                  # kitty.conf references ~/.config/kitty/kitty-startup.session
link fastfetch/neofetch.jsonc           ~/.config/fastfetch/config.jsonc

# Window manager (aerospace.toml references ~/.scripts/open_arc_window.scpt)
link aerospace/aerospace.toml           ~/.config/aerospace/aerospace.toml
link scripts                            ~/.scripts

# Editors. .zshrc sets XDG_CONFIG_HOME=$HOME, so Neovim reads ~/nvim
link nvim                               ~/nvim
link vim/.vimrc                         ~/.vimrc
link vim/snippets                       ~/.vim/snippets

# Claude Code
mkdir -p ~/.claude/hooks ~/.claude/rules
link claude/settings.json               ~/.claude/settings.json
link claude/CLAUDE.md                   ~/.claude/CLAUDE.md
for f in "$DOTFILES"/claude/hooks/*; do
    link "claude/hooks/$(basename "$f")" ~/.claude/hooks/"$(basename "$f")"
done
for f in "$DOTFILES"/claude/rules/*; do
    link "claude/rules/$(basename "$f")" ~/.claude/rules/"$(basename "$f")"
done

# Corne keyboard (QMK)
KEYMAP_DIR=~/qmk_firmware/keyboards/crkbd/keymaps/default
for f in keymap.c config.h rules.mk; do
    link "corne_keyboard/$f" "$KEYMAP_DIR/$f"
done
