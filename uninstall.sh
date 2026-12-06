#!/usr/bin/env bash
# Ambiances : retire tout (module puis base) et remet Breeze sombre et ta barre des tâches d'avant.
set -uo pipefail
cd "$(dirname "$0")"
./module-retirer.sh
./desinstaller.sh
rm -f "$HOME/.config/ambiances/source"
echo "Déconnecte-toi puis reconnecte-toi pour finir. Le dossier $(pwd) peut être supprimé."
