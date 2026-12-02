#!/usr/bin/env bash
# Applique une ambiance : thème global (couleurs, style, curseur, décoration, démarrage) et fond animé
set -euo pipefail
declare -A N=([sakura]=Sakura [foret]=Foret [neon]=Neon [encre]=Encre [lofi]=Lofi [golden]=Golden [course]=Course [abysses]=Abysses [aurore]=Aurore)
a="${1:-sakura}"; n="${N[$a]:-}"
[ -n "$n" ] || { echo "Ambiance inconnue : $a (choix : ${!N[*]})"; exit 1; }
plasma-apply-lookandfeel -a "com.framana.ambiances.$a"
plasma-apply-cursortheme "Ambiance-$n" >/dev/null 2>&1 || true
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript "
desktops().forEach(d => {
  d.wallpaperPlugin = 'com.framana.ambiances.wallpaper';
  d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General'];
  d.writeConfig('Ambiance', '$a');
})" >/dev/null
echo "Ambiance $n appliquée. Le curseur change complètement après une reconnexion."
