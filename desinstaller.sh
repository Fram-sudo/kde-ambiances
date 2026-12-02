#!/usr/bin/env bash
# Retire les couleurs et styles Ambiances et remet Breeze sombre
set -euo pipefail
plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true
plasma-apply-desktoptheme default >/dev/null 2>&1 || true
rm -f "$HOME"/.local/share/color-schemes/Ambiance*.colors
rm -rf "$HOME"/.local/share/plasma/desktoptheme/ambiance-*
echo "OK : Ambiances retiré, Breeze sombre remis."
