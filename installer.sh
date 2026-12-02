#!/usr/bin/env bash
# Ambiances - étape 1 : couleurs et styles Plasma (installation utilisateur, sans root)
set -euo pipefail
cd "$(dirname "$0")"
C="$HOME/.local/share/color-schemes"; P="$HOME/.local/share/plasma/desktoptheme"
mkdir -p "$C" "$P"
cp -f color-schemes/Ambiance*.colors "$C/"
for d in desktoptheme/ambiance-*; do rm -rf "$P/$(basename "$d")"; cp -r "$d" "$P/"; done
echo "OK : 9 jeux de couleurs et 9 styles Plasma installés."
echo "Ils apparaissent dans Paramètres système > Couleurs et Style Plasma."
