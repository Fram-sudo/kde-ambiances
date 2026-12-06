#!/usr/bin/env bash
# Applique une ambiance : thème global (couleurs, style, curseur, décoration, démarrage) et fond animé
set -uo pipefail
mkdir -p "$HOME/.cache/ambiances"; exec > >(tee "$HOME/.cache/ambiances/appliquer.log") 2>&1
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-KDE}" KDE_FULL_SESSION=true
export XCURSOR_PATH="/usr/share/icons:$HOME/.local/share/icons:$HOME/.icons:${XCURSOR_PATH:-}"
declare -A N=([sakura]=Sakura [foret]=Foret [neon]=Neon [encre]=Encre [lofi]=Lofi [golden]=Golden [course]=Course [abysses]=Abysses [aurore]=Aurore [kiku]=Kiku [hanabi]=Hanabi [chocolat]=Chocolat)
a="${1:-sakura}"; n="${N[$a]:-}"
[ -n "$n" ] || { echo "Ambiance inconnue : $a (choix : ${!N[*]})"; exit 1; }
pids=()
icons=breeze; case "$a" in foret|neon|lofi|course|abysses|aurore|hanabi) icons=breeze-dark ;; esac
# ambiance claire passée en sombre (interrupteur du centre) : mêmes fond, curseur et police, reste sombre
v="$a"; vn="$n"
if [ -f "$HOME/.local/share/color-schemes/Ambiance${n}Sombre.colors" ] && grep -qx "$a" "$HOME/.config/ambiances/sombre" 2>/dev/null; then
  v="${a}sombre"; vn="${n}Sombre"; icons=breeze-dark
fi
plasma-apply-colorscheme "Ambiance$vn" >/dev/null 2>&1 & pids+=($!)
plasma-apply-desktoptheme "ambiance-$v" >/dev/null 2>&1 & pids+=($!)
( plasma-apply-cursortheme "Ambiance-$n" >/dev/null 2>&1 || echo "curseur Ambiance-$n refusé par KDE" ) & pids+=($!)
( [ -x /usr/lib/plasma-changeicons ] && /usr/lib/plasma-changeicons "$icons" >/dev/null 2>&1 ) & pids+=($!)
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript "
desktops().forEach(d => {
  d.wallpaperPlugin = 'com.framana.ambiances.wallpaper';
  d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General'];
  d.writeConfig('Ambiance', '$a');
})" >/dev/null & pids+=($!)
# Police de l'ambiance pour KDE (menus, clic droit, fenêtres) et effet de clic à sa couleur
declare -A X=([sakura]='#be185d|Quicksand' [foret]='#5fbf8f|Nunito' [neon]='#22d3ee|Chakra Petch' [encre]='#b3261e|Zen Kaku Gothic New' [lofi]='#ffb4a2|Nunito' [golden]='#d9506f|Nunito' [course]='#ff9f1c|Inter' [abysses]='#5eead4|Nunito' [aurore]='#7cf2c4|Outfit' [kiku]='#a8480c|Zen Maru Gothic' [hanabi]='#ffb648|M PLUS Rounded 1c' [chocolat]='#8a4523|Nunito')
acc="${X[$a]%%|*}"; police="${X[$a]#*|}"
# pas d'effet de clic (retiré à ta demande), splash de l'ambiance
( kwriteconfig6 --file kwinrc --group Plugins --key mouseclickEnabled false
  gdbus call --session --dest org.kde.KWin --object-path /Effects --method org.kde.kwin.Effects.unloadEffect mouseclick >/dev/null 2>&1
  kwriteconfig6 --file ksplashrc --group KSplash --key Theme "com.framana.ambiances.$a" ) & pids+=($!)

# Écran de connexion : l'image partagée choisie une fois dans ses réglages prend l'ambiance en cours
[ -w /usr/local/share/ambiances/connexion.png ] && cp -f "$HOME/.local/share/wallpapers/Ambiances/ambiance-$a.jpg" /usr/local/share/ambiances/connexion.png

( sudo -n /usr/local/bin/ambiance-connexion "$v" >/dev/null 2>&1 ) & pids+=($!)

# Écran de verrouillage KDE : image de l'ambiance en pleine définition
img="$HOME/.local/share/wallpapers/Ambiances/ambiance-$a.jpg"
K=(--file kscreenlockerrc --group Greeter)
( kwriteconfig6 "${K[@]}" --key WallpaperPlugin org.kde.image
  kwriteconfig6 "${K[@]}" --group Wallpaper --group org.kde.image --group General --key Image "file://$img"
  kwriteconfig6 "${K[@]}" --group Wallpaper --group org.kde.image --group General --key PreviewImage "file://$img" ) & pids+=($!)
mkdir -p "$HOME/.config/ambiances"; echo "$a" > "$HOME/.config/ambiances/current"
wait "${pids[@]}"
# curseur : KWin le relit tout de suite, et tout ce qui démarre ensuite le reçoit aussi
systemctl --user set-environment XCURSOR_THEME="Ambiance-$n" 2>/dev/null || true
dbus-update-activation-environment --systemd XCURSOR_THEME="Ambiance-$n" 2>/dev/null || true
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null 2>&1 || true
# kdeglobals seulement après les outils KDE (ils réécrivent ce fichier en entier)
kwriteconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage "com.framana.ambiances.$a"
fams=$(fc-list : family 2>/dev/null)
if [[ "${fams,,}" == *"${police,,}"* ]]; then
  for k in font menuFont toolBarFont; do kwriteconfig6 --notify --file kdeglobals --group General --key "$k" "$police,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; done
  kwriteconfig6 --notify --file kdeglobals --group General --key smallestReadableFont "$police,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
  kwriteconfig6 --notify --file kdeglobals --group WM --key activeFont "$police,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
fi
echo "Ambiance $n appliquée."
