#!/usr/bin/env bash
# Remet la version que tu avais avant ./essai.sh (thème, réglages, tuiles, tout).
set -euo pipefail
Z="$HOME/.local/share/ambiances-avant.tar.gz"
[ -f "$Z" ] || { echo "Pas de copie trouvée ($Z) : rien à remettre."; exit 1; }
tar -tzf "$Z" >/dev/null || { echo "La copie est abîmée, je ne touche à rien."; exit 1; }
[ -x "$HOME/.local/share/ambiances/verrou.sh" ] && "$HOME/.local/share/ambiances/verrou.sh" retirer
systemctl --user stop ambiances-shell.service ambiances-bridge.service ambiances-audio.service ambiances-clip.service ambiances-usb.service 2>/dev/null || true
cd "$HOME"
rm -rf .local/share/ambiances .config/ambiances .local/share/plasma/look-and-feel/com.framana.ambiances.* .local/share/plasma/wallpapers/com.framana.ambiances.wallpaper .local/share/wallpapers/Ambiances .local/share/applications/ambiances-quitter.desktop
tar -xzf "$Z"
kwriteconfig6 --file kglobalshortcutsrc --group services --group ambiances-quitter.desktop --key _launch --delete
kwriteconfig6 --file kglobalshortcutsrc --group ksmserver --key "Log Out" --delete
kwriteconfig6 --file plasmarc --group OSD --key Enabled --delete
systemctl --user daemon-reload
systemctl --user start ambiances-bridge.service ambiances-audio.service ambiances-shell.service ambiances-clip.service ambiances-usb.service
systemctl --user restart plasma-plasmashell.service 2>/dev/null || true
rm -f "$Z"
# le dépôt local reprend sa branche d'avant : « ambiance update » ne ramène pas cette version
B="$HOME/.local/share/ambiances-branche-avant"; src=$(cat "$HOME/.config/ambiances/source" 2>/dev/null || true)
if [ -s "$B" ] && [ -d "$src/.git" ]; then git -C "$src" checkout -q "$(cat "$B")" && rm -f "$B"; fi
echo "C'est remis comme avant. Déconnecte-toi puis reconnecte-toi pour finir."
