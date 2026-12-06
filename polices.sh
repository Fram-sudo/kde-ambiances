#!/usr/bin/env bash
# Police du système (applis KDE, menus, titres de fenêtres) : celle choisie dans les réglages du centre
# de contrôle (~/.config/ambiances/police, par ex. Inter), sinon celle de l'ambiance.
# Usage : polices.sh <ambiance>   (appelé par appliquer.sh et par « ambiance police »)
set -uo pipefail
a="${1:-$(cat "$HOME/.config/ambiances/current" 2>/dev/null || echo sakura)}"
declare -A P=([sakura]=Quicksand [foret]=Nunito [neon]="Chakra Petch" [encre]="Zen Kaku Gothic New" [lofi]=Nunito [golden]=Nunito [course]=Inter [abysses]=Nunito [aurore]=Outfit [kiku]="Zen Maru Gothic" [hanabi]="M PLUS Rounded 1c" [chocolat]=Nunito)
police="${P[$a]:-Nunito}"
choix=$(cat "$HOME/.config/ambiances/police" 2>/dev/null || true)
[ -n "$choix" ] && police="$choix"
fams=$(fc-list : family 2>/dev/null)
if [[ "${fams,,}" != *"${police,,}"* ]]; then echo "Police $police introuvable : rien de changé"; exit 0; fi
for k in font menuFont toolBarFont; do kwriteconfig6 --notify --file kdeglobals --group General --key "$k" "$police,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; done
kwriteconfig6 --notify --file kdeglobals --group General --key smallestReadableFont "$police,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --notify --file kdeglobals --group WM --key activeFont "$police,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
echo "Police du système : $police"
