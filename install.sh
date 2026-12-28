#!/usr/bin/env bash
set -euo pipefail

# Vim- installer (Linux)
# Joke project, but the script is serious enough.

REPO="Xomagat/Vim-"
ASSET="vimm" # asset name in GitHub Releases (latest)
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
BIN_NAME="vimm"

mkdir -p "$INSTALL_DIR"

URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
OUT="$INSTALL_DIR/$BIN_NAME"

echo "Downloading Vim- ($ASSET) from $REPO..."
if command -v curl >/dev/null 2>&1; then
  curl -fL --progress-bar "$URL" -o "$OUT"
elif command -v wget >/dev/null 2>&1; then
  wget -q --show-progress -O "$OUT" "$URL"
else
  echo "Error: curl or wget is required." >&2
  exit 1
fi

chmod +x "$OUT"

echo "Done: $OUT"
echo "If 'vimm' is not found, add this folder to PATH: $INSTALL_DIR"