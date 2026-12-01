#!/usr/bin/env bash
# kde-ambiances : désinstalle tout et remet Breeze. Tes réglages KDE personnels ne sont pas touchés.
#   ./uninstall.sh              désinstalle
#   ./uninstall.sh --restore-panels   remet aussi les panneaux sauvegardés par "install.sh --panels"
set -uo pipefail
SHARE="$HOME/.local/share"; CONF="$HOME/.config/kde-ambiances"; BIN="$HOME/.local/bin"
say() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
kw()  { kwriteconfig6 "$@"; }

say "Retour à Breeze"
plasma-apply-colorscheme BreezeLight >/dev/null 2>&1 || true
plasma-apply-desktoptheme default >/dev/null 2>&1 || true
plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1 || true
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript \
  "for (const d of desktops()) { if (d.wallpaperPlugin === 'com.framana.ambiances.wallpaper') d.wallpaperPlugin = 'org.kde.image'; }" >/dev/null 2>&1 || true
"$BIN/ambiance-mode" normal >/dev/null 2>&1 || true

say "Paquets Plasma et effets KWin"
kpackagetool6 -t Plasma/Wallpaper -r com.framana.ambiances.wallpaper >/dev/null 2>&1
kpackagetool6 -t Plasma/Applet -r com.framana.controlcentre >/dev/null 2>&1
kpackagetool6 -t Plasma/LookAndFeel -r com.framana.ambiances >/dev/null 2>&1
kpackagetool6 -t KWin/Script -r ambiances-video >/dev/null 2>&1
kpackagetool6 -t KWin/Effect -r ambiances-entree >/dev/null 2>&1
kw --file kwinrc --group Plugins --key ambiances-videoEnabled --delete
kw --file kwinrc --group Plugins --key ambiances-entreeEnabled --delete
kw --file kscreenlockerrc --group Greeter --key Theme --delete
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null 2>&1 || true

say "Thèmes, polices, scripts"
rm -f "$SHARE"/color-schemes/Ambiance*.colors "$SHARE"/konsole/Ambiance*.colorscheme "$SHARE/konsole/Ambiance.profile"
rm -rf "$SHARE"/plasma/desktoptheme/ambiance-* "$SHARE"/icons/Ambiance-* "$SHARE/fonts/kde-ambiances" "$SHARE/kde-ambiances"
rm -f "$BIN"/ambiance "$BIN"/ambiance-mode "$BIN"/ambiance-detect "$BIN"/ambiance-helper
rm -f "$SHARE/applications/ambiance-mode-next.desktop" "$SHARE/applications/ambiance-next.desktop"
kw --file kglobalshortcutsrc --group services --group ambiance-mode-next.desktop --key _launch --delete
kw --file kglobalshortcutsrc --group services --group ambiance-next.desktop --key _launch --delete

say "Modes automatiques"
systemctl --user disable --now ambiance-travail-on.timer ambiance-travail-off.timer >/dev/null 2>&1 || true
rm -f "$HOME"/.config/systemd/user/ambiance-*
systemctl --user daemon-reload
[[ -f "$HOME/.config/gamemode.ini" ]] && sed -i '/ambiance-mode/d' "$HOME/.config/gamemode.ini"

if [[ "${1:-}" == "--restore-panels" && -f "$CONF/panels-backup.appletsrc" ]]; then
    say "Panneaux d'origine"
    systemctl --user stop plasma-plasmashell
    cp "$CONF/panels-backup.appletsrc" "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
    systemctl --user start plasma-plasmashell
fi
rm -rf "$CONF"
fc-cache -f >/dev/null 2>&1 || true
say "Terminé. Redémarre Plasma : systemctl --user restart plasma-plasmashell"
