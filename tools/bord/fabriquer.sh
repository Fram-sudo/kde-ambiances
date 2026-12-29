#!/usr/bin/env bash
# Refait le .qsb du bord des boutons après une modification de bord.frag (outil qsb de Qt 6, qt6-shadertools)
set -euo pipefail
cd "$(dirname "$0")"; q=$(command -v qsb || ls /usr/lib/qt6/bin/qsb)
"$q" --glsl "300 es,140,150,330" --hlsl 50 --msl 12 -o ../../module/shell/components/bord.frag.qsb bord.frag
