#!/usr/bin/env bash
# Regenera as imagens de docs/img/. Requer Python 3, Pillow e as fontes DejaVu (FONT_DIR se estiverem em outro lugar).
set -euo pipefail
cd "$(dirname "$0")"
for f in img1 img2 img3 img4; do python3 "$f.py"; done
echo "Imagens atualizadas em docs/img/"
