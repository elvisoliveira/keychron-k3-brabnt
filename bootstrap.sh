#!/bin/sh
# From zero to a compiled 'brabnt' firmware for the Keychron K3 Version 3
# (ANSI, white / LED-matrix, WB32 MCU). Clones the pinned Keychron QMK tree,
# sets up a Python 3.11 venv, builds the wb32-dfu-updater flasher, drops this
# repo's keymap into the tree, and compiles. Idempotent.
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
QMK="$DIR/.qmk"            # cloned Keychron tree (1.6 GB, gitignored)
VENV="$DIR/.venv"
TOOLS="$DIR/.tools"
KB="keychron/k3_version_3/ansi/white"
KM="brabnt"

# Keychron's own QMK fork (K3 v3 is QMK/VIA-native), pinned for reproducibility.
QMK_URL="https://github.com/Keychron/qmk_firmware.git"
QMK_BRANCH="wls_2025q1"
QMK_PIN="c8b2b237b4ef09765e48cbb5c1fdb0afd164289f"

for t in uv git arm-none-eabi-gcc cmake; do
    command -v "$t" >/dev/null || { echo "missing prerequisite: $t"; exit 1; }
done

# 1) Keychron QMK tree, pinned.
if [ ! -d "$QMK/.git" ]; then
    echo ">> cloning $QMK_URL ($QMK_BRANCH)"
    git clone --depth 1 --branch "$QMK_BRANCH" "$QMK_URL" "$QMK"
    ( cd "$QMK" && git fetch --depth 1 origin "$QMK_PIN" && git checkout -q "$QMK_PIN" )
fi
echo ">> init submodules"
( cd "$QMK" && git submodule update --init --depth 1 lib/chibios lib/chibios-contrib lib/lufa lib/printf )

# 2) Python 3.11 venv. The Keychron tree's QMK base predates py3.12 (uses ast.Num).
if [ ! -x "$VENV/bin/qmk" ]; then
    echo ">> python 3.11 venv + qmk deps"
    uv python install 3.11
    uv venv --python 3.11 "$VENV"
    uv pip install --python "$VENV/bin/python" qmk -r "$QMK/requirements.txt"
fi

# 3) wb32-dfu-updater (CMake + libusb). Built locally, not installed system-wide.
if [ -z "$(find "$TOOLS" -name wb32-dfu-updater_cli -type f 2>/dev/null | head -1)" ]; then
    echo ">> building wb32-dfu-updater"
    mkdir -p "$TOOLS"
    [ -d "$TOOLS/wb32-dfu-updater/.git" ] || \
        git clone --depth 1 https://github.com/WestberryTech/wb32-dfu-updater.git "$TOOLS/wb32-dfu-updater"
    ( cd "$TOOLS/wb32-dfu-updater" && cmake -B build && cmake --build build )
fi

# 4) Drop our keymap into the tree and build.
ln -sfn "$DIR/keymap" "$QMK/keyboards/$KB/keymaps/$KM"
# ALLOW_WARNINGS=yes: the pinned tree's wireless driver trips -Werror on newer
# GCC (e.g. unused-but-set 'checksum' in lkbt51.c); don't fail the build on it.
echo ">> building $KB:$KM"
( cd "$QMK" && PATH="$VENV/bin:$PATH" make "$KB:$KM" QMK_BIN=qmk ALLOW_WARNINGS=yes )

echo
echo "built: $QMK/.build/keychron_k3_version_3_ansi_white_brabnt.bin"
echo "flash: slider to Cable, hold Esc while plugging USB-C, then ./flash.sh"
