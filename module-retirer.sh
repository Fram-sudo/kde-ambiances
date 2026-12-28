#!/usr/bin/env bash
# Retire le module (dock, pastilles, centre de contrôle) et remet ta barre des tâches d'avant
set -uo pipefail
S="$HOME/.local/share/ambiances"; B="$HOME/.local/bin"; SAVE="$S/sauvegarde"
systemctl --user disable --now ambiances-shell.service ambiances-bridge.service ambiances-audio.service ambiances-detect.service ambiances-clip.service ambiances-usb.service 2>/dev/null
rm -f "$HOME"/.config/systemd/user/ambiances-*.service; systemctl --user daemon-reload
rm -f "$B"/ambiance "$B"/ambiance-{helper,mode,detect,audio,bridge,open,usb,capture,maj} "$B"/ambiances-shell-start
rm -f "$HOME"/.local/share/applications/ambiances-{cc,next,clip,apps,launcher,aide,mode,quitter}.desktop "$HOME"/.local/share/applications/ambiances-capture-*.desktop
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-launcher.desktop --key _launch --delete
for m in lancer zone fenetre ecran video; do kwriteconfig6 --file kglobalshortcutsrc --group services --group "ambiances-capture-$m.desktop" --key _launch --delete; done
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-quitter.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group ksmserver --key "Log Out" --delete      # Ctrl+Alt+Suppr rendu à KDE
kwriteconfig6 --file plasmarc --group OSD --key Enabled --delete
[ -x "$S/verrou.sh" ] && "$S/verrou.sh" retirer; rm -f "$S/verrou.sh"
# Spectacle retrouve ses raccourcis d'origine
for k in _launch ActiveWindowScreenShot FullScreenScreenShot RectangularRegionScreenShot RecordRegion; do
    kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.spectacle.desktop --key "$k" --delete
done
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-clip.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell --key "show-on-mouse-pos" --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-cc.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-aide.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-mode.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-next.desktop --key _launch --delete
kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta --delete
for k in "Switch One Desktop to the Left" "Switch One Desktop to the Right" "Switch to Desktop 1" "Switch to Desktop 2" "Switch to Desktop 3" "Switch to Desktop 4"; do
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "$k" --delete
done
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell --key "activate application launcher" --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch --delete
kwriteconfig6 --file krunnerrc --group General --key FreeFloating --delete
if [ -f "$SAVE/plasma-org.kde.plasma.desktop-appletsrc" ]; then
  systemctl --user stop plasma-plasmashell.service
  cp -f "$SAVE/plasma-org.kde.plasma.desktop-appletsrc" "$HOME/.config/"
  systemctl --user start plasma-plasmashell.service
fi
[ -x "$S/quickshell.sh" ] && "$S/quickshell.sh" retirer; rm -rf "$S/quickshell" "$S/quickshell.sh"
sudo rm -f /etc/sudoers.d/ambiances /usr/local/bin/ambiance-connexion; sudo rm -rf /usr/share/icons/Ambiance-*
# écran de connexion : il reprend son image, ses couleurs et sa police d'origine (seulement si c'est bien nous qui les avions mises)
I=(--file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image --group General --key Image)
if [ -f /etc/plasmalogin.conf ] && [[ "$(kreadconfig6 "${I[@]}" 2>/dev/null)" == */usr/local/share/ambiances/* ]]; then sudo kwriteconfig6 "${I[@]}" --delete; fi
H=$(getent passwd plasmalogin | cut -d: -f6)
if [ -n "$H" ] && sudo grep -qs '^name=ambiance-' "$H/.config/plasmarc"; then sudo rm -f "$H/.config/plasmarc" "$H/.config/kdeglobals"; fi
# SDDM : pareil, il reprend son réglage et ses couleurs d'avant
for f in /usr/share/sddm/themes/*/theme.conf.user; do
  grep -qs /usr/local/share/ambiances "$f" || continue
  if [ -f "$f.avant-ambiances" ]; then sudo mv -f "$f.avant-ambiances" "$f"; else sudo rm -f "$f"; fi
done
H=$(getent passwd sddm | cut -d: -f6)
if [ -n "$H" ] && sudo grep -qs '^name=ambiance-' "$H/.config/plasmarc"; then
  for f in plasmarc kdeglobals; do if sudo test -f "$H/.config/$f.avant-ambiances"; then sudo mv -f "$H/.config/$f.avant-ambiances" "$H/.config/$f"; else sudo rm -f "$H/.config/$f"; fi; done
fi
sudo rm -rf /usr/local/share/ambiances /usr/local/share/fonts/ambiances /usr/local/share/plasma/desktoptheme/ambiance-*
rm -rf "$S/shell" "$S/bridge" "$SAVE"; rm -f "$S/appliquer.sh" "$S/polices.sh" "$S/root.sig" "$S/VERSION"
echo "OK : module retiré, barre des tâches remise. Reconnecte-toi pour remettre les raccourcis d'origine."
