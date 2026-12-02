#!/usr/bin/env bash
# Applique une ambiance : thème global (couleurs, style, curseur, décoration, démarrage) et fond animé
set -uo pipefail
mkdir -p "$HOME/.cache/ambiances"; exec > >(tee "$HOME/.cache/ambiances/appliquer.log") 2>&1
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-KDE}" KDE_FULL_SESSION=true
declare -A N=([sakura]=Sakura [foret]=Foret [neon]=Neon [encre]=Encre [lofi]=Lofi [golden]=Golden [course]=Course [abysses]=Abysses [aurore]=Aurore)
a="${1:-sakura}"; n="${N[$a]:-}"
[ -n "$n" ] || { echo "Ambiance inconnue : $a (choix : ${!N[*]})"; exit 1; }
if ! plasma-apply-lookandfeel -a "com.framana.ambiances.$a"; then
  echo "thème global refusé, application pièce par pièce"
  plasma-apply-colorscheme "Ambiance$n"; plasma-apply-desktoptheme "ambiance-$a"
fi
plasma-apply-cursortheme "Ambiance-$n" >/dev/null 2>&1 || true
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript "
desktops().forEach(d => {
  d.wallpaperPlugin = 'com.framana.ambiances.wallpaper';
  d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General'];
  d.writeConfig('Ambiance', '$a');
})" >/dev/null
# Écran de verrouillage KDE (natif) avec le fond animé de l'ambiance, sans sa propre horloge
K=(--file kscreenlockerrc --group Greeter)
kwriteconfig6 "${K[@]}" --key WallpaperPlugin com.framana.ambiances.wallpaper
for kv in "Ambiance=$a" ShowClock=false ShowHalo=false Animated=true; do
  kwriteconfig6 "${K[@]}" --group Wallpaper --group com.framana.ambiances.wallpaper --group General --key "${kv%%=*}" "${kv#*=}"
done
mkdir -p "$HOME/.config/ambiances"; echo "$a" > "$HOME/.config/ambiances/current"
echo "Ambiance $n appliquée. Le curseur change complètement après une reconnexion."
