#!/usr/bin/env bash
# Refait les deux fichiers .qsb du fond d'écran après une modification des .vert / .frag (outil qsb de Qt 6, qt6-shadertools)
set -euo pipefail
cd "$(dirname "$0")"; q=$(command -v qsb || ls /usr/lib/qt6/bin/qsb)
for f in vagues.vert vagues.frag; do "$q" --glsl "300 es,140,150,330" --hlsl 50 --msl 12 -o "../../wallpaper/contents/ui/$f.qsb" "$f"; done
