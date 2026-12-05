#!/bin/bash
# Installs everything needed to compile and flash the Corne (crkbd/rev1, Pro Micro) on macOS.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
QMK_HOME="$HOME/qmk_firmware"
KEYMAP_DIR="$QMK_HOME/keyboards/crkbd/keymaps/default"

if ! command -v brew >/dev/null; then
    echo "Homebrew is required: https://brew.sh" >&2
    exit 1
fi

# Newer Homebrew refuses to load formulas from third-party taps until they're trusted.
brew tap qmk/qmk
brew tap osx-cross/avr
if brew help trust >/dev/null 2>&1; then
    brew trust --tap qmk/qmk osx-cross/avr
fi

# qmk CLI, AVR compiler and flasher.
# isl, mpfr and libmpc are listed explicitly: avr-gcc@8 breaks with "Library not loaded" if they're missing.
brew install qmk/qmk/qmk osx-cross/avr/avr-gcc@8 osx-cross/avr/avr-binutils avrdude gmp isl mpfr libmpc

# QMK firmware repo
if [ ! -d "$QMK_HOME" ]; then
    qmk setup -y -H "$QMK_HOME"
fi

# Link this keymap into the firmware repo and make it the default target
mkdir -p "$KEYMAP_DIR"
for f in keymap.c config.h rules.mk; do
    ln -sfn "$DIR/$f" "$KEYMAP_DIR/$f"
done
qmk config user.qmk_home="$QMK_HOME" user.keyboard=crkbd/rev1 user.keymap=default

qmk doctor
