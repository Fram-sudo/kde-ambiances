#!/usr/bin/env bash
# Ambiances - étape 1 : couleurs et styles Plasma (installation utilisateur, sans root)
set -euo pipefail
cd "$(dirname "$0")"
C="$HOME/.local/share/color-schemes"; P="$HOME/.local/share/plasma/desktoptheme"
I="$HOME/.local/share/icons"
mkdir -p "$C" "$P" "$I"
cp -f color-schemes/Ambiance*.colors "$C/"
for d in desktoptheme/ambiance-*; do rm -rf "$P/$(basename "$d")"; cp -r "$d" "$P/"; done
for d in cursors/Ambiance-*; do rm -rf "$I/$(basename "$d")"; cp -a "$d" "$I/"; done
echo "OK : 9 jeux de couleurs et 9 styles Plasma et 9 curseurs installés."
echo "Ils apparaissent dans Paramètres système > Couleurs, Style Plasma et Curseurs."
echo "Raccourci : ./appliquer.sh sakura (ou foret, neon, encre, lofi, golden, course, abysses, aurore)"
