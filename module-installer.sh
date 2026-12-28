#!/usr/bin/env bash
# Ambiances - étape 5 : dock, 3 pastilles du haut et centre de contrôle (Quickshell)
# Retrait complet : ./module-retirer.sh
set -euo pipefail
cd "$(dirname "$0")"
S="$HOME/.local/share/ambiances"; B="$HOME/.local/bin"; U="$HOME/.config/systemd/user"; A="$HOME/.local/share/applications"
SAVE="$S/sauvegarde"
[ "${1:-}" = --besoin-root ] || [ -d "$HOME/.local/share/plasma/look-and-feel/com.framana.ambiances.sakura" ] || { echo "Installe d'abord la base : ./installer.sh"; exit 1; }

. ./paquets.sh   # FAMILLE (arch ou debian), PAQUETS et de quoi les installer
# Tout ce qui demande le mot de passe est ici. Si rien n'y a changé depuis la dernière fois, on saute :
# la plupart des mises à jour se font donc sans mot de passe.
signature() { { sed -n '/^# >>> root/,/^# <<< root/p' module-installer.sh; echo "${PAQUETS[*]} ${FABRIQUE[*]:-}"; grep '\.ttf ' installer.sh; find color-schemes desktoptheme cursors module/ambiance-connexion \( -type f -o -type l \) | LC_ALL=C sort | while IFS= read -r f; do if [ -L "$f" ]; then readlink "$f"; else sha1sum "$f"; fi; done; } | sha1sum | cut -d' ' -f1; }
besoin_root() { [ "$(cat "$S/root.sig" 2>/dev/null)" != "$(signature)" ] || [ -n "$(paquets_manquants)" ] || [ ! -x /usr/local/bin/ambiance-connexion ]; }
if [ "${1:-}" = --besoin-root ]; then if besoin_root; then echo oui; else echo non; fi; exit 0; fi
if besoin_root; then
# >>> root
echo "1/6 Paquets nécessaires"
paquets_installer

# luminosité des écrans externes (DDC/CI)
echo i2c-dev | sudo tee /etc/modules-load.d/i2c-dev.conf >/dev/null; sudo modprobe i2c-dev 2>/dev/null || true   # déjà intégré au noyau, ou chargé au prochain démarrage
# polices des ambiances pour tout le système (écran de connexion compris)
if [ -d "$HOME/.local/share/fonts/ambiances" ]; then sudo mkdir -p /usr/local/share/fonts/ambiances; sudo cp -f "$HOME"/.local/share/fonts/ambiances/*.ttf /usr/local/share/fonts/ambiances/ 2>/dev/null || true; sudo fc-cache -f /usr/local/share/fonts/ambiances >/dev/null || true; fi

# image de l'écran de connexion, mise à jour à chaque changement d'ambiance
sudo install -d -m 755 /usr/local/share/ambiances
[ -f /usr/local/share/ambiances/connexion.png ] || sudo install -m 644 -o "$USER" "$HOME/.local/share/wallpapers/Ambiances/ambiance-sakura.jpg" /usr/local/share/ambiances/connexion.png
# l'écran de connexion lit directement cette image (ses réglages copient sinon une image figée ailleurs)
[ -f /etc/plasmalogin.conf ] && sudo kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file:///usr/local/share/ambiances/connexion.png"

# SDDM (Ubuntu, TUXEDO OS, KDE neon…) : son thème prend la même image ; son réglage d'avant est gardé à côté
if command -v sddm >/dev/null && [ ! -f /etc/plasmalogin.conf ]; then
  t=$(cat /usr/lib/sddm/sddm.conf.d/*.conf /etc/sddm.conf.d/*.conf /etc/sddm.conf 2>/dev/null | sed -n 's/^Current=\(.*\)$/\1/p' | tail -1 || true); t="/usr/share/sddm/themes/${t:-breeze}"
  if grep -qs '^background=' "$t/theme.conf"; then
    [ ! -f "$t/theme.conf.user" ] || grep -qs /usr/local/share/ambiances "$t/theme.conf.user" || sudo cp -f "$t/theme.conf.user" "$t/theme.conf.user.avant-ambiances"
    printf '[General]\ntype=image\nbackground=/usr/local/share/ambiances/connexion.png\n' | sudo tee "$t/theme.conf.user" >/dev/null
  fi
fi

# écran de connexion : couleurs, police et style de l'ambiance (règle sudo limitée à un seul script)
C=/usr/local/share/ambiances/connexion; T=$(mktemp -d)
declare -A POL=([sakura]=Quicksand [foret]=Nunito [neon]="Chakra Petch" [encre]="Zen Kaku Gothic New" [lofi]=Nunito [golden]=Nunito [course]=Inter [abysses]=Nunito [aurore]=Outfit [sakurasombre]=Quicksand [encresombre]="Zen Kaku Gothic New" [goldensombre]=Nunito [kiku]="Zen Maru Gothic" [hanabi]="M PLUS Rounded 1c" [chocolat]=Nunito [kikusombre]="Zen Maru Gothic" [chocolatsombre]=Nunito)
for f in color-schemes/Ambiance*.colors; do
  id=$(basename "$f" .colors); id=${id#Ambiance}; id=${id,,}
  { cat "$f"; printf '\n[General]\nfont=%s,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\n' "${POL[$id]}"; } > "$T/$id.kdeglobals"
done
sudo install -d -m 755 "$C" /usr/local/share/plasma/desktoptheme
sudo install -m 644 "$T"/*.kdeglobals "$C/"; rm -rf "$T"
sudo cp -r desktoptheme/ambiance-* /usr/local/share/plasma/desktoptheme/
# curseurs dans le dossier système : KWin et l'outil de KDE les trouvent tout de suite, quel que soit XCURSOR_PATH
for d in cursors/Ambiance-*; do sudo rm -rf "/usr/share/icons/$(basename "$d")"; sudo cp -a "$d" /usr/share/icons/; done
sudo install -m 755 module/ambiance-connexion /usr/local/bin/ambiance-connexion
echo "$USER ALL=(root) NOPASSWD: /usr/local/bin/ambiance-connexion" | sudo tee /etc/sudoers.d/ambiances >/dev/null
sudo chmod 440 /etc/sudoers.d/ambiances
sudo visudo -cf /etc/sudoers.d/ambiances >/dev/null || sudo rm -f /etc/sudoers.d/ambiances
# <<< root
mkdir -p "$S"; signature > "$S/root.sig"
else echo "1/6 Paquets et écran de connexion : rien de nouveau, pas besoin du mot de passe"; fi
# Quickshell : celui des paquets, ou le nôtre quand le système n'en a pas (Ubuntu 24.04, TUXEDO OS). Avant de toucher au bureau.
mkdir -p "$S"; cp -f quickshell.sh "$S/"; rm -rf "$S/quickshell"; cp -r quickshell "$S/"; chmod +x "$S/quickshell.sh"
if [ "$FAMILLE" = debian ] && ! quickshell_du_systeme; then "$S/quickshell.sh" fabriquer
else "$S/quickshell.sh" retirer; fi
QS=qs; [ ! -x "$B/qs" ] || QS="$B/qs"   # un raccourci clavier ne connaît pas toujours ~/.local/bin
verifier_outils

echo "2/6 Sauvegarde de ta disposition actuelle"
mkdir -p "$SAVE" "$B" "$U" "$A"
if [ ! -f "$SAVE/plasma-org.kde.plasma.desktop-appletsrc" ]; then
  cp -f "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" "$SAVE/" 2>/dev/null || true
  cp -f "$HOME/.config/kglobalshortcutsrc" "$HOME/.config/kwinrc" "$SAVE/" 2>/dev/null || true
fi

echo "3/6 Copie des fichiers"
rm -rf "$S/shell" "$S/bridge"; cp -r module/shell module/bridge "$S/"
pkill -u "$(id -u)" -f "ambiance-helper sound-play" 2>/dev/null || true; rm -f "$HOME/.cache/ambiances/sons/"*.s16   # bruits de fond, retirés en 4.3.0
cp -f appliquer.sh "$S/appliquer.sh"
cp -f polices.sh "$S/polices.sh"
find module/bin -maxdepth 1 -type f -exec cp --remove-destination {} "$B/" \;   # fichier neuf : « ambiance update » est en train de tourner, on ne réécrit pas dessous
ln -sf "$S/bridge/ambiance-bridge" "$B/ambiance-bridge"
# écran verrouillé : posé mais pas activé ; « ambiance verrou essai » puis « ambiance verrou activer »
cp -f verrou.sh "$S/verrou.sh"; ./verrou.sh poser
chmod +x "$S/verrou.sh" "$B"/ambiance* "$S/bridge/ambiance-bridge" "$S/appliquer.sh" "$S/polices.sh"
cp -f module/systemd/*.service "$U/"
[ -f "$HOME/.config/ambiances/current" ] || { mkdir -p "$HOME/.config/ambiances"; echo sakura > "$HOME/.config/ambiances/current"; }

# un raccourci déjà posé (peut-être changé dans Réglages > Raccourcis) est gardé tel quel
touche() {   # touche <nom> <raccourcis séparés par des virgules>
  local g="ambiances-$1.desktop" v
  v=$(kreadconfig6 --file kglobalshortcutsrc --group services --group "$g" --key _launch 2>/dev/null || true)
  [ -n "$v" ] || kwriteconfig6 --file kglobalshortcutsrc --group services --group "$g" --key _launch "$(printf '%s' "$2" | tr ',' '\t')"
}
echo "4/6 Raccourcis (actifs après reconnexion) : Meta+C centre de contrôle, Meta+Shift+A ambiance suivante, Meta seul = recherche"
cat > "$A/ambiances-cc.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : centre de contrôle
Exec=$QS -p $S/shell ipc call cc toggle
X-KDE-Shortcuts=Meta+C
NoDisplay=true
D
cat > "$A/ambiances-clip.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : presse-papiers
Exec=$QS -p $S/shell ipc call clip toggle
X-KDE-Shortcuts=Meta+V
NoDisplay=true
D
rm -f "$A/ambiances-apps.desktop"   # ancien « tous les logiciels », remplacé par le lanceur
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-apps.desktop --key _launch --delete
# lanceur unique (Meta seul passe par KWin, voir plus bas) ; le pont le transmet à la coque sans délai
cat > "$A/ambiances-launcher.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : lanceur
Exec=gdbus call --session --dest fr.framana.Ambiances --object-path /Bridge --method fr.framana.Ambiances.Bridge.launcher
X-KDE-Shortcuts=Meta,Meta+Space,Meta+A,Alt+Space
NoDisplay=true
D
# captures : on range le centre et les panneaux avant que Spectacle prenne l'image
cap() {   # cap <mode> <nom> <raccourcis séparés par des virgules>
cat > "$A/ambiances-capture-$1.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : capture ($2)
Exec=$B/ambiance-capture $1
X-KDE-Shortcuts=$3
NoDisplay=true
D
touche "capture-$1" "$3"
}
cap lancer "Spectacle" "Print"
cap zone "zone" "Meta+Shift+S,Meta+Shift+Print"
cap fenetre "fenêtre" "Meta+Print"
cap ecran "écran entier" "Shift+Print"
cap video "vidéo" "Meta+Shift+R"
# ces touches étaient à Spectacle : on les lui retire (module-retirer.sh les lui rend)
for k in _launch ActiveWindowScreenShot FullScreenScreenShot RectangularRegionScreenShot RecordRegion; do
    kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.spectacle.desktop --key "$k" none
done
cat > "$A/ambiances-aide.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : aide-mémoire des raccourcis
Exec=$QS -p $S/shell ipc call aide toggle
X-KDE-Shortcuts=Meta+/,Meta+F1
NoDisplay=true
D
touche aide "Meta+/,Meta+F1"
cat > "$A/ambiances-mode.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : mode suivant
Exec=$B/ambiance-mode next
X-KDE-Shortcuts=Meta+J
NoDisplay=true
D
touche mode "Meta+J"
cat > "$A/ambiances-next.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : ambiance suivante
Exec=$B/ambiance next
X-KDE-Shortcuts=Meta+Shift+A
NoDisplay=true
D
touche cc "Meta+C"
touche next "Meta+Shift+A"
touche clip "Meta+V"
touche launcher "Meta,Meta+Space,Meta+A,Alt+Space"
# écran Quitter : Ctrl+Alt+Suppr, à la place de celui de KDE (qui reprend la main si la coque ne répond pas)
cat > "$A/ambiances-quitter.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiances : quitter
Exec=sh -c "$QS -p $S/shell ipc call quitter toggle || gdbus call --session --dest org.kde.LogoutPrompt --object-path /LogoutPrompt --method org.kde.LogoutPrompt.promptAll"
X-KDE-Shortcuts=Ctrl+Alt+Del
NoDisplay=true
D
touche quitter "Ctrl+Alt+Del"
kwriteconfig6 --file kglobalshortcutsrc --group ksmserver --key "Log Out" "none,Ctrl+Alt+Del,Log Out"
# le volume se voit déjà dans la pastille du milieu : on coupe la bulle de KDE (sauf sur un portable, où elle montre aussi la luminosité)
[ -n "$(ls -A /sys/class/backlight 2>/dev/null)" ] || kwriteconfig6 --file plasmarc --group OSD --key Enabled false
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell --key "show-on-mouse-pos" "none,Meta+V,Afficher le presse-papiers à la position de la souris"   # Meta+V libéré pour le nôtre
kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta "fr.framana.Ambiances,/Bridge,fr.framana.Ambiances.Bridge,launcher"   # Meta seul, aussi déclaré plus haut (le lanceur ignore le double appel)
# bureaux virtuels au clavier : Meta+Ctrl+← / → (et Meta+Ctrl+1..4 pour aller droit à un bureau)
kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "Switch One Desktop to the Left" "Meta+Ctrl+Left,Meta+Ctrl+Left,Switch One Desktop to the Left"
kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "Switch One Desktop to the Right" "Meta+Ctrl+Right,Meta+Ctrl+Right,Switch One Desktop to the Right"
for i in 1 2 3 4; do kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "Switch to Desktop $i" "Meta+Ctrl+$i,Ctrl+F$i,Switch to Desktop $i"; done
kwriteconfig6 --file kwinrc --group Windows --key RollOverDesktops true   # du dernier bureau on revient au premier
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true
kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch "$(printf 'Alt+F2\tSearch')"   # KRunner reste là pour « Chercher partout »
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell --key "activate application launcher" "$(printf 'Alt+F1,Meta\tAlt+F1,Activate Application Launcher')"
kquitapp6 krunner >/dev/null 2>&1 || true
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null 2>&1 || true

echo "5/6 Retrait de la barre des tâches Plasma (remplacée par le dock, remise par module-retirer.sh)"
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript \
  'panels().forEach(p => p.remove())' >/dev/null || true

echo "6/6 Démarrage des services"
systemctl --user daemon-reload
systemctl --user reenable ambiances-shell.service >/dev/null 2>&1 || true   # remet la coque sur la session graphique (une version l'a fait démarrer trop tôt)
systemctl --user enable --now ambiances-bridge.service ambiances-audio.service ambiances-shell.service ambiances-clip.service ambiances-usb.service
systemctl --user enable ambiances-detect.service
systemctl --user restart ambiances-bridge.service ambiances-audio.service ambiances-shell.service ambiances-clip.service ambiances-usb.service   # prend tout de suite la nouvelle version
"$S/appliquer.sh" "$(cat "$HOME/.config/ambiances/current")" >/dev/null || true
"$B/ambiance-detect" >/dev/null 2>&1 || true   # matériel : écrans, luminosité, manettes...
echo "Écran verrouillé des ambiances : essaie-le avec « ambiance verrou essai », puis « ambiance verrou activer »."
echo "OK. Déconnecte-toi puis reconnecte-toi pour activer les raccourcis."
