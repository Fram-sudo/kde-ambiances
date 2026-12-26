#!/usr/bin/env bash
# Ambiances : retire tout (module puis base) et remet Breeze sombre et ta barre des tâches d'avant.
#   ./uninstall.sh        garde tes réglages et le dossier du thème, pour pouvoir réinstaller
#   ./uninstall.sh tout   supprime aussi tes réglages, l'historique du presse-papiers et le dossier du thème
set -uo pipefail
cd "$(dirname "$0")"; ici=$(pwd)
[ "$(id -u)" -ne 0 ] || { echo "Lance-le avec ton compte, pas avec sudo : il demandera le mot de passe quand il le faut."; exit 1; }
tout=0
case "${1:-}" in
  "") ;;
  tout|--tout|all)
    tout=1
    echo "Ça va supprimer le thème, et aussi :"
    echo "  - tes réglages, tes tuiles et tes épinglés (~/.config/ambiances), avec leurs sauvegardes"
    echo "  - l'historique du presse-papiers (~/.cache/cliphist)"
    [ "$ici" = "$HOME/.local/share/ambiances-src" ] && echo "  - le dossier du thème ($ici)"
    echo "Tes captures d'écran restent. Il n'y a pas de retour en arrière."
    read -r -p "Tape oui pour continuer : " r || r=""
    [ "${r,,}" = oui ] || [ "${r,,}" = yes ] || { echo "Annulé, rien n'a été touché."; exit 0; } ;;
  *) echo "usage : ambiance uninstall [tout]"; exit 1 ;;
esac
./module-retirer.sh
./desinstaller.sh
if [ "$tout" = 1 ]; then
  cd "$HOME"
  rm -rf "$HOME/.config/ambiances" "$HOME/.local/share/ambiances" "$HOME/.cache/ambiances" "$HOME/.cache/cliphist" "$HOME/.local/share/ambiances-sauvegardes"
  rm -f "$HOME/.local/share/ambiances-avant.tar.gz" "$HOME/.local/share/ambiances-branche-avant"
  # seulement le dossier que l'installation a créé : un clone rangé ailleurs est à toi
  if [ "$ici" = "$HOME/.local/share/ambiances-src" ]; then rm -rf "$ici"; else echo "Le dossier $ici reste là : supprime-le si tu n'en as plus besoin."; fi
else
  rm -f "$HOME/.config/ambiances/source"
  echo
  echo "Gardés, au cas où tu reviendrais :"
  echo "  - tes réglages : ~/.config/ambiances"
  echo "  - le dossier du thème : $ici"
  echo "Pour réinstaller : bash \"$ici/install.sh\""
  echo "Pour les supprimer aussi : bash \"$ici/uninstall.sh\" tout"
fi
echo
echo "C'est retiré. Déconnecte-toi puis reconnecte-toi pour finir."
