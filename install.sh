#!/usr/bin/env bash
set -euo pipefail

# Vim- installer (Linux)
# Joke project, but the script is serious enough.

REPO="Xomagat/Vim-"
ASSET="vimm" # asset name in GitHub Releases (latest)
INSTALL_DIR="${INSTALL_DIR:-$HOME/vimm}"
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

# Download syntax files (optional, for highlighting)
SYNTAX_DIR="$INSTALL_DIR/syntax"
mkdir -p "$SYNTAX_DIR"
for f in cpp.json c.json cs.json fab.json; do
  SYNTAX_URL="https://raw.githubusercontent.com/${REPO}/main/syntax/$f"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$SYNTAX_URL" -o "$SYNTAX_DIR/$f" 2>/dev/null || true
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$SYNTAX_DIR/$f" "$SYNTAX_URL" 2>/dev/null || true
  fi
done

# Add install dir to PATH in common shell profile files (if not already there)
add_path_to_file() {
  local file="$1"
  if [ -f "$file" ]; then
    if ! grep -Fq "$INSTALL_DIR" "$file"; then
      {
        echo ""
        echo "# Vim-"
        echo "export PATH=\"$INSTALL_DIR:\$PATH\""
      } >> "$file"
      echo "Added $INSTALL_DIR to PATH in $file"
    fi
  fi
}

added=0
for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
  if [ -f "$rc" ]; then
    add_path_to_file "$rc"
    added=1
  fi
done

if [ "$added" -eq 0 ]; then
  printf '\n# Vim-\nexport PATH="%s:$PATH"\n' "$INSTALL_DIR" >> "$HOME/.profile"
  echo "Added $INSTALL_DIR to PATH in $HOME/.profile"
fi

export PATH="$INSTALL_DIR:$PATH"

echo "Done: $OUT"
echo "Open a new terminal (or source your shell profile), then run: vimm"