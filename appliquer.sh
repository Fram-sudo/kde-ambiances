#!/usr/bin/env bash
# Applique une ambiance : couleurs, style Plasma, curseur, décoration Breeze
set -euo pipefail
declare -A N=([sakura]=Sakura [foret]=Foret [neon]=Neon [encre]=Encre [lofi]=Lofi [golden]=Golden [course]=Course [abysses]=Abysses [aurore]=Aurore)
a="${1:-sakura}"; n="${N[$a]:-}"
[ -n "$n" ] || { echo "Ambiance inconnue : $a (choix : ${!N[*]})"; exit 1; }
plasma-apply-colorscheme "Ambiance$n"
plasma-apply-desktoptheme "ambiance-$a"
plasma-apply-cursortheme "Ambiance-$n"
# Décoration Breeze : elle prend les couleurs de barre de titre de l'ambiance
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null 2>&1 || true
echo "Ambiance $n appliquée. Le curseur change complètement après une reconnexion."
