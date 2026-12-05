#!/usr/bin/env bash
# Retire le module (dock, pastilles, centre de contrôle) et remet ta barre des tâches d'avant
set -uo pipefail
S="$HOME/.local/share/ambiances"; B="$HOME/.local/bin"; SAVE="$S/sauvegarde"
systemctl --user disable --now ambiances-shell.service ambiances-bridge.service ambiances-audio.service ambiances-detect.service ambiances-clip.service ambiances-usb.service 2>/dev/null
rm -f "$HOME"/.config/systemd/user/ambiances-*.service; systemctl --user daemon-reload
rm -f "$B"/ambiance "$B"/ambiance-{helper,mode,detect,audio,bridge,open,usb}
rm -f "$HOME"/.local/share/applications/ambiances-{cc,next,clip,apps}.desktop
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-clip.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell --key "show-on-mouse-pos" --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-cc.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-next.desktop --key _launch --delete
kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta --delete
kwriteconfig6 --file kglobalshortcutsrc --group plasmashell --key "activate application launcher" --delete
kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch --delete
kwriteconfig6 --file krunnerrc --group General --key FreeFloating --delete
if [ -f "$SAVE/plasma-org.kde.plasma.desktop-appletsrc" ]; then
  systemctl --user stop plasma-plasmashell.service
  cp -f "$SAVE/plasma-org.kde.plasma.desktop-appletsrc" "$HOME/.config/"
  systemctl --user start plasma-plasmashell.service
fi
sudo rm -f /etc/sudoers.d/ambiances /usr/local/bin/ambiance-connexion; sudo rm -rf /usr/share/icons/Ambiance-*
rm -rf "$S/shell" "$S/bridge" "$SAVE"
echo "OK : module retiré, barre des tâches remise. Reconnecte-toi pour remettre les raccourcis d'origine."
