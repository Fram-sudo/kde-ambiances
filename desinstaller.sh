#!/usr/bin/env bash
# Retire les couleurs et styles Ambiances et remet Breeze sombre
set -euo pipefail
plasma-apply-lookandfeel -a org.kde.breezedark.desktop >/dev/null 2>&1 || true
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript 'desktops().forEach(d => { d.wallpaperPlugin = "org.kde.image" })' >/dev/null 2>&1 || true
plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true
plasma-apply-desktoptheme default >/dev/null 2>&1 || true
plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1 || true
for k in font menuFont toolBarFont smallestReadableFont; do kwriteconfig6 --file kdeglobals --group General --key "$k" --delete; done
kwriteconfig6 --file kdeglobals --group WM --key activeFont --delete
kwriteconfig6 --file kwinrc --group Plugins --key mouseclickEnabled --delete
gdbus call --session --dest org.kde.KWin --object-path /Effects --method org.kde.kwin.Effects.unloadEffect mouseclick >/dev/null 2>&1 || true
rm -f "$HOME"/.local/share/color-schemes/Ambiance*.colors
rm -rf "$HOME"/.local/share/plasma/desktoptheme/ambiance-*
rm -rf "$HOME"/.local/share/icons/Ambiance-* "$HOME"/.icons/Ambiance-* "$HOME/.config/environment.d/90-ambiances-curseurs.conf"
rm -rf "$HOME"/.local/share/plasma/look-and-feel/com.framana.ambiances.*
rm -rf "$HOME"/.local/share/plasma/wallpapers/com.framana.ambiances.wallpaper
rm -rf "$HOME"/.local/share/fonts/ambiances "$HOME"/.local/share/wallpapers/Ambiances
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin --delete >/dev/null 2>&1 || true
# l'écran verrouillé de KDE pointait vers une de nos images : il reprend la sienne
for k in Image PreviewImage; do kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key "$k" --delete >/dev/null 2>&1 || true; done
kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.kde.breeze.desktop >/dev/null 2>&1 || true
echo "OK : Ambiances retiré, Breeze sombre remis."
