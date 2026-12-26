#!/usr/bin/env bash
# video-shotcraft shablonining 11 ta ovoz faylini tekshirilgan versiyadan yuklaydi.
# Ularning bir qismida litsenziya aniq emas, shuning uchun git'ga qo'shilmaydi.
set -euo pipefail
COMMIT=ab34074c46f78e9bce3ea8455203d5c684f136eb
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/.claude/skills/video-shotcraft/template/public/audio"
for f in click-camera impact-cine keyboard pop riser-cine sparkle swoosh-quick transition-snap transition-soft whoosh-big whoosh-fast; do
  curl -fsSL "https://raw.githubusercontent.com/Vincentwei1021/video-shotcraft/$COMMIT/template/public/audio/$f.mp3" -o "$DEST/$f.mp3"
  echo "+ $f.mp3"
done
