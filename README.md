# keychron-k3-brabnt

`brabnt` QMK keymap for the **Keychron K3 Version 3** (ANSI, white / LED-matrix,
WB32 MCU). ABNT2 helpers + a couple of held-modifier shortcuts.

K3 v3 is QMK/VIA-native, so this builds on **Keychron's own QMK fork**
(`wls_2025q1`), pinned in `bootstrap.sh`.

## Build & flash
```sh
./bootstrap.sh   # clone pinned tree, py3.11 venv, build wb32 flasher, compile
# slider to Cable, hold Esc while plugging USB-C, then:
./flash.sh
```
`bootstrap.sh` generates `.qmk/`, `.venv/`, `.tools/` (gitignored).

**Needs:** `uv`, `git`, `arm-none-eabi-gcc`, `cmake`, `libusb` headers.
Python 3.11 because the tree's QMK base breaks on 3.12+.

## Enter the bootloader
Set the side slider to **Cable**, hold **Esc** while plugging USB-C. The
keyboard enumerates as a WB32 DFU device (`wb32-dfu-updater_cli -l` shows
"Found DFU"). No disassembly. If `flash.sh` can't reach it, a libusb udev rule
or running it as root may be needed.

## Files
`keymap/keymap.c` (layout) · `bootstrap.sh` (build) · `flash.sh` (flash).
