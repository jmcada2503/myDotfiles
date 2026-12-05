# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal dotfiles (`~/.dotfiles`). No build system, tests, or linter. Configs are **symlinked into place**, so editing a file here changes the live config immediately.

## Setup

- `scripts/install_binaries/macos.sh` — brew formulae + casks (kitty, aerospace, claude-code), alerter, tmux-resurrect clone, Vundle, headless `Lazy! sync`. `--with-keyboard` also runs the Corne script. Idempotent.
- `scripts/create_symlinks/macos.sh` — the source of truth for what gets linked where. Idempotent; an existing real file/dir at a destination is moved to `<dest>.bak.<timestamp>`. Links zsh, tmux, kitty (whole dir → `~/.config/kitty`), fastfetch (`neofetch.jsonc` → `config.jsonc`), aerospace, `scripts/` → `~/.scripts` (aerospace.toml references it), nvim → `~/nvim`, vim (`.vimrc`, snippets), Claude Code (settings, CLAUDE.md, hooks, rules), and the Corne QMK keymap.
- A new config only becomes active after adding a `link` line to that script (and running it). Recommended order: symlinks first, then install.
- `corne_keyboard/install_dependencies.sh` — QMK toolchain setup for the keyboard (see `corne_keyboard/readme.md`; then `qmk compile` / `qmk flash`).

## Layout

- **macOS (active):** `aerospace/`, `zsh/macos/`, `tmux/`, `nvim/`, `kitty/`, `claude/`, `corne_keyboard/`.
- **Linux/Arch (legacy, not wired to any install script):** `bspwm/`, `polybar/`, `sxhkd/`, `sxhkdrc/`, `zsh/arch/`, and most of `scripts/` (monitor/brightness/wifi/lock helpers).
- `nvim/` has its own `nvim/CLAUDE.md` with load order and editing conventions — read it before touching Neovim config. Note: `zsh/macos/.zshrc` sets `XDG_CONFIG_HOME=$HOME`, so Neovim reads config from `~/nvim` (the symlink), not `~/.config/nvim`.
- `tmux/scripts/` (`sessionizer`, `session_quitter`) are referenced by absolute `~/.dotfiles/...` paths from `.tmux.conf` — don't move them. tmux prefix is `C-a`.

## Claude Code config (`claude/`)

- `claude/CLAUDE.md` is the **user's global** `~/.claude/CLAUDE.md` (via symlink) — not instructions for this repo. Edit it only to change global behavior.
- `claude/hooks/`: `stash_command.sh` (PreToolUse; stashes last tool call keyed by `TMUX_PANE`) feeds `notify.sh` (Notification/Stop; macOS notification with tmux session/window context). The two are coupled via temp files in `/tmp/ccnotifs`; debug log at `/tmp/ccnotifs/debug.log`.
- `claude/settings.json` is the global settings file and contains machine-specific values (e.g. `awsCredentialExport` path under `/Users/jmcada/...`, which differs from this machine's home). `claude/rules/amazon-*-do-not-delete.md` are Amazon-environment rules; leave them intact.

## Corne keyboard

`keymap.c`/`config.h`/`rules.mk` are symlinked into `~/qmk_firmware/keyboards/crkbd/keymaps/default/`. Board is `crkbd/rev1` (Pro Micro), designed for a Spanish ISO macOS layout; keycodes `0x0035`/`0x0064` look swapped but are intentional.
