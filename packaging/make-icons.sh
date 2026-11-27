#!/usr/bin/env bash
# Renders assets/icon.svg into every format the packages need:
#   packaging/icon.ico                     Windows .exe icon (16..256 px)
#   packaging/icons/hicolor/<N>x<N>/...    Linux desktop icons
#
# Needs: rsvg-convert, python3 with Pillow.
set -euo pipefail
cd "$(dirname "$0")/.."

SVG=assets/icon.svg
OUT=packaging
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

sizes=(16 22 24 32 48 64 128 256 512)
for s in "${sizes[@]}"; do
  rsvg-convert -w "$s" -h "$s" "$SVG" -o "$tmp/$s.png"
  install -Dm644 "$tmp/$s.png" "$OUT/icons/hicolor/${s}x${s}/apps/pdstheme.png"
done
install -Dm644 "$SVG" "$OUT/icons/hicolor/scalable/apps/pdstheme.svg"

python3 - "$tmp" "$OUT/icon.ico" <<'PY'
import sys
from pathlib import Path

from PIL import Image

src, dst = Path(sys.argv[1]), Path(sys.argv[2])
# Each size is rendered from the SVG on its own, so small icons stay crisp.
ico_sizes = [16, 24, 32, 48, 64, 128, 256]
frames = {s: Image.open(src / f"{s}.png").convert("RGBA") for s in ico_sizes}
# Pillow keeps only sizes that fit the base image, so the largest one goes first.
frames[max(ico_sizes)].save(
    dst,
    format="ICO",
    sizes=[(s, s) for s in ico_sizes],
    append_images=[frames[s] for s in ico_sizes if s != max(ico_sizes)],
)
print(f"wrote {dst} ({dst.stat().st_size} bytes)")
PY
