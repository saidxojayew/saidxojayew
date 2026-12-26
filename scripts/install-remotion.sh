#!/usr/bin/env bash
# Remotion'ning rasmiy skillarini tekshirilgan versiyadan .claude/skills/ ga yuklaydi (git'ga qo'shilmaydi).
set -euo pipefail
COMMIT=2d814248b8204fd4ee081ec67a8d334f020a3b88
DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.claude/skills"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
git -C "$TMP" init -q
git -C "$TMP" fetch -q --depth 1 https://github.com/remotion-dev/skills "$COMMIT"
git -C "$TMP" checkout -q FETCH_HEAD
for d in "$TMP"/skills/remotion-*/; do
  name="$(basename "$d")"
  mkdir -p "$DEST/$name"
  cp -R "$d." "$DEST/$name/"
  echo "+ $name"
done
