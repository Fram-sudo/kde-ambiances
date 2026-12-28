#!/usr/bin/env bash
# Ambiances - étape 1 : couleurs et styles Plasma (installation utilisateur, sans root)
set -euo pipefail
cd "$(dirname "$0")"
C="$HOME/.local/share/color-schemes"; P="$HOME/.local/share/plasma/desktoptheme"
I="$HOME/.local/share/icons"
mkdir -p "$C" "$P" "$I"
# le thème global d'avant, pour le remettre si tu retires Ambiances
if [ ! -d "$HOME/.local/share/plasma/look-and-feel/com.framana.ambiances.sakura" ]; then
  avant=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage 2>/dev/null || true)
  case "$avant" in ""|com.framana.ambiances.*) ;; *) mkdir -p "$HOME/.config/ambiances"; printf '%s' "$avant" > "$HOME/.config/ambiances/theme-avant" ;; esac
fi
cp -f color-schemes/Ambiance*.colors "$C/"
for d in desktoptheme/ambiance-*; do rm -rf "$P/$(basename "$d")"; cp -r "$d" "$P/"; done
for d in cursors/Ambiance-*; do rm -rf "$I/$(basename "$d")"; cp -a "$d" "$I/"; done
# KDE ne cherche les curseurs que dans les dossiers de XCURSOR_PATH s'il est défini (CachyOS le définit) :
# on y ajoute les dossiers de l'utilisateur, et on les copie aussi dans ~/.icons (cherché partout)
mkdir -p "$HOME/.icons"; for d in cursors/Ambiance-*; do rm -rf "$HOME/.icons/$(basename "$d")"; cp -a "$d" "$HOME/.icons/"; done
mkdir -p "$HOME/.config/environment.d"
printf 'XCURSOR_PATH=${XCURSOR_PATH:-/usr/share/icons}:%s/.local/share/icons:%s/.icons\n' "$HOME" "$HOME" > "$HOME/.config/environment.d/90-ambiances-curseurs.conf"
L="$HOME/.local/share/plasma/look-and-feel"; W="$HOME/.local/share/plasma/wallpapers"; F="$HOME/.local/share/fonts/ambiances"
mkdir -p "$L" "$W" "$F"
for d in lookandfeel/com.framana.ambiances.*; do rm -rf "$L/$(basename "$d")"; cp -r "$d" "$L/"; done
# prénom de l'accueil (« Bonjour <prénom> ») : premier mot du nom complet du compte, sinon l'identifiant
prenom=$(getent passwd "$USER" | cut -d: -f5 | cut -d, -f1 | awk '{print $1}'); [ -n "$prenom" ] || prenom="$USER"
prenom="$(printf '%s' "${prenom:0:1}" | tr '[:lower:]' '[:upper:]')${prenom:1}"; prenom=${prenom//[\\\"\/&]/}
sed -i "s/__PRENOM__/$prenom/" "$L"/com.framana.ambiances.*/contents/splash/Splash.qml
rm -rf "$W/com.framana.ambiances.wallpaper"; cp -r wallpaper "$W/com.framana.ambiances.wallpaper"
# Polices des ambiances (Google Fonts, licence OFL)
gf="https://github.com/google/fonts/raw/main/ofl"
while read -r nom url; do
  [ -s "$F/$nom" ] || curl -fsSL -o "$F/$nom" "$gf/$url" || echo "Police non téléchargée : $nom (pas grave, une police par défaut la remplace)"
done <<'LISTE'
Quicksand.ttf quicksand/Quicksand%5Bwght%5D.ttf
Nunito.ttf nunito/Nunito%5Bwght%5D.ttf
Outfit.ttf outfit/Outfit%5Bwght%5D.ttf
Inter.ttf inter/Inter%5Bopsz%2Cwght%5D.ttf
SpaceGrotesk.ttf spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf
ChakraPetch-Regular.ttf chakrapetch/ChakraPetch-Regular.ttf
ChakraPetch-Medium.ttf chakrapetch/ChakraPetch-Medium.ttf
ChakraPetch-SemiBold.ttf chakrapetch/ChakraPetch-SemiBold.ttf
ChakraPetch-Bold.ttf chakrapetch/ChakraPetch-Bold.ttf
ZenKakuGothicNew-Regular.ttf zenkakugothicnew/ZenKakuGothicNew-Regular.ttf
ZenKakuGothicNew-Medium.ttf zenkakugothicnew/ZenKakuGothicNew-Medium.ttf
ZenKakuGothicNew-Bold.ttf zenkakugothicnew/ZenKakuGothicNew-Bold.ttf
ShipporiMincho-Regular.ttf shipporimincho/ShipporiMincho-Regular.ttf
ShipporiMincho-SemiBold.ttf shipporimincho/ShipporiMincho-SemiBold.ttf
ShipporiMincho-Bold.ttf shipporimincho/ShipporiMincho-Bold.ttf
ZenOldMincho-Regular.ttf zenoldmincho/ZenOldMincho-Regular.ttf
ZenOldMincho-SemiBold.ttf zenoldmincho/ZenOldMincho-SemiBold.ttf
ZenOldMincho-Bold.ttf zenoldmincho/ZenOldMincho-Bold.ttf
ZenMaruGothic-Regular.ttf zenmarugothic/ZenMaruGothic-Regular.ttf
ZenMaruGothic-Medium.ttf zenmarugothic/ZenMaruGothic-Medium.ttf
ZenMaruGothic-Bold.ttf zenmarugothic/ZenMaruGothic-Bold.ttf
MochiyPopOne-Regular.ttf mochiypopone/MochiyPopOne-Regular.ttf
MPLUSRounded1c-Regular.ttf mplusrounded1c/MPLUSRounded1c-Regular.ttf
MPLUSRounded1c-Medium.ttf mplusrounded1c/MPLUSRounded1c-Medium.ttf
MPLUSRounded1c-Bold.ttf mplusrounded1c/MPLUSRounded1c-Bold.ttf
Fraunces.ttf fraunces/Fraunces%5BSOFT%2CWONK%2Copsz%2Cwght%5D.ttf
Fraunces-Italic.ttf fraunces/Fraunces-Italic%5BSOFT%2CWONK%2Copsz%2Cwght%5D.ttf
KaushanScript-Regular.ttf kaushanscript/KaushanScript-Regular.ttf
PinyonScript-Regular.ttf pinyonscript/PinyonScript-Regular.ttf
LISTE
mkdir -p "$HOME/.local/share/wallpapers/Ambiances"; rm -f "$HOME/.local/share/wallpapers/Ambiances/"*.png; cp -f images/*.jpg "$HOME/.local/share/wallpapers/Ambiances/"
fc-cache -f "$F" >/dev/null 2>&1 || true
echo "OK : 12 jeux de couleurs et 12 styles Plasma, 12 curseurs, 12 thèmes globaux et les fonds animés installés."
echo "Ils apparaissent dans Paramètres système > Couleurs et thèmes > Thème global."
echo "Raccourci : ./appliquer.sh sakura (ou foret, neon, encre, lofi, golden, course, abysses, aurore, kiku, hanabi, chocolat)"
