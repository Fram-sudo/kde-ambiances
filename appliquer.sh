#!/usr/bin/env bash
# Applique une ambiance : thème global (couleurs, style, curseur, décoration, démarrage) et fond animé
set -uo pipefail
mkdir -p "$HOME/.cache/ambiances"; exec > >(tee "$HOME/.cache/ambiances/appliquer.log") 2>&1
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-KDE}" KDE_FULL_SESSION=true
declare -A N=([sakura]=Sakura [foret]=Foret [neon]=Neon [encre]=Encre [lofi]=Lofi [golden]=Golden [course]=Course [abysses]=Abysses [aurore]=Aurore)
a="${1:-sakura}"; n="${N[$a]:-}"
[ -n "$n" ] || { echo "Ambiance inconnue : $a (choix : ${!N[*]})"; exit 1; }
( if ! plasma-apply-lookandfeel -a "com.framana.ambiances.$a"; then
  echo "thème global refusé, application pièce par pièce"
  plasma-apply-colorscheme "Ambiance$n"; plasma-apply-desktoptheme "ambiance-$a"
fi
plasma-apply-cursortheme "Ambiance-$n" >/dev/null 2>&1 || true ) &
p1=$!
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript "
desktops().forEach(d => {
  d.wallpaperPlugin = 'com.framana.ambiances.wallpaper';
  d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General'];
  d.writeConfig('Ambiance', '$a');
})" >/dev/null &
p2=$!
# Police de l'ambiance pour KDE (menus, clic droit, fenêtres) et effet de clic à sa couleur
declare -A X=([sakura]='#be185d|Quicksand' [foret]='#5fbf8f|Nunito' [neon]='#22d3ee|Chakra Petch' [encre]='#b3261e|Zen Kaku Gothic New' [lofi]='#ffb4a2|Nunito' [golden]='#d9506f|Nunito' [course]='#ff9f1c|Inter' [abysses]='#5eead4|Nunito' [aurore]='#7cf2c4|Outfit')
acc="${X[$a]%%|*}"; police="${X[$a]#*|}"
if fc-list | grep -qi "$police"; then
  for k in font menuFont toolBarFont; do kwriteconfig6 --notify --file kdeglobals --group General --key "$k" "$police,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; done
  kwriteconfig6 --notify --file kdeglobals --group General --key smallestReadableFont "$police,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
  kwriteconfig6 --notify --file kdeglobals --group WM --key activeFont "$police,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
  dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:1 int32:0 2>/dev/null || true
fi
# pas d'effet de clic (retiré à ta demande)
kwriteconfig6 --file kwinrc --group Plugins --key mouseclickEnabled false
gdbus call --session --dest org.kde.KWin --object-path /Effects --method org.kde.kwin.Effects.unloadEffect mouseclick >/dev/null 2>&1 || true

# Écran de connexion : l'image partagée choisie une fois dans ses réglages prend l'ambiance en cours
[ -w /usr/local/share/ambiances/connexion.png ] && cp -f "$HOME/.local/share/wallpapers/Ambiances/ambiance-$a.png" /usr/local/share/ambiances/connexion.png

# Écran de verrouillage KDE : image de l'ambiance en pleine définition
img="$HOME/.local/share/wallpapers/Ambiances/ambiance-$a.png"
K=(--file kscreenlockerrc --group Greeter)
kwriteconfig6 "${K[@]}" --key WallpaperPlugin org.kde.image
kwriteconfig6 "${K[@]}" --group Wallpaper --group org.kde.image --group General --key Image "file://$img"
kwriteconfig6 "${K[@]}" --group Wallpaper --group org.kde.image --group General --key PreviewImage "file://$img"
mkdir -p "$HOME/.config/ambiances"; echo "$a" > "$HOME/.config/ambiances/current"
wait "$p1" "$p2"
echo "Ambiance $n appliquée. Le curseur change complètement après une reconnexion."
