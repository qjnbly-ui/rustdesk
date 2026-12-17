#!/bin/bash
# Makes every app icon from n3xra/brand/icon-source.png (square PNG, 1024px, transparent).
# Uses only tools that ship with macOS (sips, iconutil, python3). To change the icon,
# replace icon-source.png and run: bash n3xra/brand/make-icons.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
SRC=n3xra/brand/icon-source.png
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
png() { sips -s format png -z "$2" "$2" "$SRC" --out "$1" >/dev/null; }

png res/icon.png 1024
png res/mac-icon.png 1024
png res/32x32.png 32
png res/64x64.png 64
png res/128x128.png 128
png res/128x128@2x.png 256
png flutter/assets/icon.png 256
png flutter/assets/logo.png 256

for s in 16 24 32 48 64 128 256; do png "$TMP/$s.png" $s; done
# ICO files holding PNG images (supported since Windows Vista).
python3 - "$TMP" <<'PY'
import struct, sys
tmp = sys.argv[1]
def ico(out, sizes):
    imgs = [open(f"{tmp}/{s}.png", "rb").read() for s in sizes]
    head = struct.pack("<HHH", 0, 1, len(imgs))
    off = 6 + 16 * len(imgs)
    dirs = b""
    for s, d in zip(sizes, imgs):
        dirs += struct.pack("<BBBBHHII", s % 256, s % 256, 0, 0, 1, 32, len(d), off)
        off += len(d)
    open(out, "wb").write(head + dirs + b"".join(imgs))
ico("res/icon.ico", [16, 24, 32, 48, 64, 128, 256])
ico("flutter/windows/runner/resources/app_icon.ico", [16, 24, 32, 48, 64, 128, 256])
ico("res/tray-icon.ico", [16, 24, 32, 48])
PY

SET="$TMP/AppIcon.iconset"
mkdir "$SET"
for s in 16 32 128 256 512; do
  png "$SET/icon_${s}x${s}.png" $s
  png "$SET/icon_${s}x${s}@2x.png" $((s * 2))
done
iconutil -c icns "$SET" -o flutter/macos/Runner/AppIcon.icns
echo "Icons updated."
