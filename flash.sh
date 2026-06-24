#!/bin/sh
# Flash a firmware to the K3 v3 over its WB32 DFU bootloader.
#   ./flash.sh            -> flashes the built brabnt firmware
#   ./flash.sh <file.bin> -> flashes an arbitrary .bin
#
# Enter the bootloader first: set the side slider to Cable, hold Esc while
# plugging in USB-C. The keyboard then shows up as a WB32 DFU device.
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
BIN="${1:-$DIR/.qmk/.build/keychron_k3_version_3_ansi_white_brabnt.bin}"
FLASHER="$(find "$DIR/.tools" -name wb32-dfu-updater_cli -type f 2>/dev/null | head -1)"

[ -n "$FLASHER" ] && [ -x "$FLASHER" ] || { echo "flasher missing — run ./bootstrap.sh first"; exit 1; }
[ -f "$BIN" ] || { echo "firmware not found: $BIN — run ./bootstrap.sh"; exit 1; }

if ! "$FLASHER" -l 2>/dev/null | grep -q "Found DFU"; then
    echo "WB32 DFU device not found."
    echo "set the slider to Cable, hold Esc while plugging USB-C, then re-run."
    exit 1
fi

echo "flashing: $BIN"
"$FLASHER" -D "$BIN" && "$FLASHER" -R
