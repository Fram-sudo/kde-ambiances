#!/usr/bin/env bash
# Ambiances pour TUXEDO OS : installation en une commande.
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/systemes/tuxedo/install.sh)"
# Il vérifie que c'est le bon système, puis lance l'installation du thème (install.sh), la même partout.
set -euo pipefail
RAW="https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/${AMBIANCES_BRANCH:-main}"
if ! { [ ! -d /var/lib/pacman/local ] && grep -qiE '^(ID|NAME|PRETTY_NAME)=.*tuxedo' /etc/os-release 2>/dev/null; } && [ "${AMBIANCES_FORCER:-}" != tuxedo ]; then
  printf '\033[31m%s\033[0m\n' "Cette commande est pour TUXEDO OS. Ce n'est pas ton système, je ne touche à rien."
  echo "Les autres commandes sont ici : https://github.com/Fram-sudo/kde-ambiances#installer"; exit 1
fi
export AMBIANCES_POUR=tuxedo
ici="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -f "$ici/../../module-installer.sh" ]; then exec bash "$ici/../../install.sh"; fi
s=$(curl -fsSL "$RAW/install.sh") || { echo "Pas de connexion à GitHub, réessaie plus tard."; exit 1; }
exec bash -c "$s"
