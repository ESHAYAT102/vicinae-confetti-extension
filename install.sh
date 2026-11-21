#!/bin/bash
# Installs the Confetti extension for Vicinae.
#
#   ./install.sh               install (or update) from this checkout
#   ./install.sh --uninstall   remove it
#   curl -fsSL https://gitlab.eshayat.com/eshayat/vicinae-confetti-extension/-/raw/main/install.sh | bash
#
# The extension is plain files (no build step): package.json, confetti.js, confetti.py and assets/icon.png,
# copied into Vicinae's extensions folder.
set -euo pipefail

BASE_URL="${CONFETTI_BASE_URL:-https://gitlab.eshayat.com/eshayat/vicinae-confetti-extension/-/raw/main}"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/vicinae/extensions/confetti"
FILES=(package.json confetti.js confetti.py assets/icon.png)

if [ "${1:-}" = "--uninstall" ]; then
  rm -rf "$DEST"
  echo "confetti: removed $DEST"
  exit 0
fi

# 1. what the animation needs: Python with GTK 3, cairo and the layer-shell bindings, and Node for Vicinae
missing=()
python3 - <<'PY' 2>/dev/null || missing+=(python-gobject python-cairo gtk3 gtk-layer-shell)
import gi, cairo
gi.require_version("Gtk", "3.0"); gi.require_version("Gdk", "3.0"); gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gtk, Gdk, GtkLayerShell
PY
if [ "${#missing[@]}" -gt 0 ]; then
  echo "confetti: missing Python/GTK dependencies"
  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm "${missing[@]}"
  else
    echo "  install: ${missing[*]}" >&2
    exit 1
  fi
fi
command -v vicinae >/dev/null 2>&1 || echo "confetti: note: vicinae is not on PATH (installing the files anyway)"

# 2. the files: from this checkout when run from one, otherwise downloaded
here=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$(dirname "${BASH_SOURCE[0]}")/confetti.py" ]; then
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
mkdir -p "$DEST/assets"
for f in "${FILES[@]}"; do
  if [ -n "$here" ]; then
    install -Dm644 "$here/$f" "$DEST/$f"
  else
    curl -fsSL "$BASE_URL/$f" -o "$DEST/$f"
  fi
done
chmod +x "$DEST/confetti.py"

echo "confetti: installed to $DEST"
echo "confetti: open Vicinae and run \"Confetti\" (if it is not listed, restart Vicinae)"
