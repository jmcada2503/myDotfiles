#!/bin/bash

# -sfn: replace existing links and don't follow a link to a dir (avoids nested links on re-run)
ln -sfn ~/.dotfiles/nvim ~/nvim
ln -sfn ~/.dotfiles/zsh/macos/.zshrc ~/.zshrc
ln -sfn ~/.dotfiles/tmux/.tmux.conf ~/.tmux.conf
mkdir -p ~/.config/aerospace
ln -sfn ~/.dotfiles/aerospace/aerospace.toml ~/.config/aerospace/aerospace.toml

# Claude Code
mkdir -p ~/.claude ~/.claude/hooks
ln -sfn ~/.dotfiles/claude/settings.json ~/.claude/settings.json
ln -sfn ~/.dotfiles/claude/CLAUDE.md ~/.claude/CLAUDE.md
ln -sfn ~/.dotfiles/claude/hooks/notify.sh ~/.claude/hooks/notify.sh
ln -sfn ~/.dotfiles/claude/hooks/stash_command.sh ~/.claude/hooks/stash_command.sh
ln -sfn ~/.dotfiles/claude/hooks/clawd-mascot-notif-icon.png ~/.claude/hooks/clawd-mascot-notif-icon.png

# Corne keyboard (QMK)
mkdir -p ~/qmk_firmware/keyboards/crkbd/keymaps/default
ln -sfn ~/.dotfiles/corne_keyboard/keymap.c ~/qmk_firmware/keyboards/crkbd/keymaps/default/keymap.c
ln -sfn ~/.dotfiles/corne_keyboard/config.h ~/qmk_firmware/keyboards/crkbd/keymaps/default/config.h
ln -sfn ~/.dotfiles/corne_keyboard/rules.mk ~/qmk_firmware/keyboards/crkbd/keymaps/default/rules.mk
