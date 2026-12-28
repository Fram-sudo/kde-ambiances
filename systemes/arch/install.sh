#!/usr/bin/env bash
# Ambiances pour Arch et ses dérivées (CachyOS, EndeavourOS, Manjaro…) : installation en une commande.
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/systemes/arch/install.sh)"
# Il vérifie que c'est le bon système, puis lance l'installation du thème (install.sh), la même partout.
set -euo pipefail
RAW="https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/${AMBIANCES_BRANCH:-main}"
if ! [ -d /var/lib/pacman/local ] && [ "${AMBIANCES_FORCER:-}" != arch ]; then
  printf '\033[31m%s\033[0m\n' "Cette commande est pour Arch et ses dérivées (CachyOS, EndeavourOS, Manjaro…). Ce n'est pas ton système, je ne touche à rien."
  echo "Les autres commandes sont ici : https://github.com/Fram-sudo/kde-ambiances#installer"; exit 1
fi
export AMBIANCES_POUR=arch
ici="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -f "$ici/../../module-installer.sh" ]; then exec bash "$ici/../../install.sh"; fi
s=$(curl -fsSL "$RAW/install.sh") || { echo "Pas de connexion à GitHub, réessaie plus tard."; exit 1; }
exec bash -c "$s"
