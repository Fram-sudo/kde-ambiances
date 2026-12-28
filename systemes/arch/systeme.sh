# Arch et dérivées : CachyOS, EndeavourOS, Manjaro…
PAQUETS=(quickshell cava python-gobject qt6-websockets qt6-webengine wl-clipboard libnotify kde-cli-tools ddcutil cliphist)

paquets_manquants() { pacman -T "${PAQUETS[@]}" 2>/dev/null || true; }
paquets_possibles() { :; }
paquets_installer() { sudo pacman -S --needed --noconfirm "${PAQUETS[@]}"; }

# l'écran de connexion lit directement notre image (ses réglages copient sinon une image figée ailleurs)
connexion_image() {
  [ ! -f /etc/plasmalogin.conf ] || sudo kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file:///usr/local/share/ambiances/connexion.png"
}
# il reprend son image, ses couleurs et sa police d'origine (seulement si c'est bien nous qui les avions mises)
connexion_retirer() {
  local H I=(--file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image --group General --key Image)
  if [ -f /etc/plasmalogin.conf ] && [[ "$(kreadconfig6 "${I[@]}" 2>/dev/null)" == */usr/local/share/ambiances/* ]]; then sudo kwriteconfig6 "${I[@]}" --delete; fi
  H=$(getent passwd plasmalogin | cut -d: -f6)
  if [ -n "$H" ] && sudo grep -qs '^name=ambiance-' "$H/.config/plasmarc"; then sudo rm -f "$H/.config/plasmarc" "$H/.config/kdeglobals"; fi
}

moteur_preparer() { :; }     # Quickshell vient des paquets
moteur_retirer() { :; }
