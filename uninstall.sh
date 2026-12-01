#!/usr/bin/env bash
# kde-ambiances : désinstalle tout et remet Breeze. Tes réglages KDE personnels ne sont pas touchés.
#   ./uninstall.sh              désinstalle
#   ./uninstall.sh --restaurer        remet aussi tout comme avant "install.sh --propre" (réglages KDE, Bureau)
#   ./uninstall.sh --restore-panels   remet seulement les panneaux sauvegardés par "install.sh --panels"
set -uo pipefail
SHARE="$HOME/.local/share"; CONF="$HOME/.config/kde-ambiances"; BIN="$HOME/.local/bin"
say() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
kw()  { kwriteconfig6 "$@"; }

say "Retour à Breeze"
plasma-apply-colorscheme BreezeLight >/dev/null 2>&1 || true
plasma-apply-desktoptheme default >/dev/null 2>&1 || true
plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1 || true
for k in font menuFont toolBarFont smallestReadableFont; do kw --file kdeglobals --group General --key "$k" --delete; done
kw --file kdeglobals --group WM --key activeFont --delete
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript \
  "for (const d of desktops()) { if (d.wallpaperPlugin === 'com.framana.ambiances.wallpaper') d.wallpaperPlugin = 'org.kde.image'; }" >/dev/null 2>&1 || true
"$BIN/ambiance-mode" normal >/dev/null 2>&1 || true

say "Paquets Plasma et effets KWin"
kpackagetool6 -t Plasma/Wallpaper -r com.framana.ambiances.wallpaper >/dev/null 2>&1
kpackagetool6 -t Plasma/Applet -r com.framana.controlcentre >/dev/null 2>&1
kpackagetool6 -t Plasma/Applet -r com.framana.dock >/dev/null 2>&1
kpackagetool6 -t Plasma/Applet -r com.framana.desktops >/dev/null 2>&1
kpackagetool6 -t Plasma/Applet -r com.framana.status >/dev/null 2>&1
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
rm -f "$BIN"/ambiance "$BIN"/ambiance-mode "$BIN"/ambiance-detect "$BIN"/ambiance-helper "$BIN"/ambiance-audio "$BIN"/ambiance-doctor
rm -f "$SHARE/applications/ambiance-mode-next.desktop" "$SHARE/applications/ambiance-next.desktop"
kw --file kglobalshortcutsrc --group services --group ambiance-mode-next.desktop --key _launch --delete
kw --file kglobalshortcutsrc --group services --group ambiance-next.desktop --key _launch --delete

say "Modes automatiques"
systemctl --user disable --now ambiance-travail-on.timer ambiance-travail-off.timer ambiance-audio.service >/dev/null 2>&1 || true
rm -f "$HOME"/.config/systemd/user/ambiance-*
systemctl --user daemon-reload
[[ -f "$HOME/.config/gamemode.ini" ]] && sed -i '/ambiance-mode/d' "$HOME/.config/gamemode.ini"

BKROOT="$HOME/.local/share/kde-ambiances-sauvegardes"
[[ ! -f "$BKROOT/originale" && -f "$BKROOT/derniere" ]] && mv "$BKROOT/derniere" "$BKROOT/originale"
if [[ "${1:-}" == "--restaurer" && -f "$BKROOT/originale" ]]; then
    BK="$(cat "$BKROOT/originale")"
    say "Retour à tes réglages d'avant ($BK)"
    systemctl --user stop plasma-plasmashell
    rm -f "$HOME/.config/kscreenlockerrc" "$HOME/.config/gamemode.ini"
    tar xzf "$BK/config-kde.tar.gz" -C "$HOME"
    if [[ -d "$BK/Bureau" ]]; then
        DESK="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"; mkdir -p "$DESK"
        mv "$BK/Bureau"/* "$BK/Bureau"/.[!.]* "$DESK/" 2>/dev/null || true
    fi
    systemctl --user start plasma-plasmashell
    echo "   Déconnecte-toi et reconnecte-toi pour finir."
elif [[ "${1:-}" == "--restore-panels" && -f "$CONF/panels-backup.appletsrc" ]]; then
    say "Panneaux d'origine"
    systemctl --user stop plasma-plasmashell
    cp "$CONF/panels-backup.appletsrc" "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
    systemctl --user start plasma-plasmashell
fi
rm -rf "$CONF"
fc-cache -f >/dev/null 2>&1 || true
say "Terminé. Redémarre Plasma : systemctl --user restart plasma-plasmashell"
