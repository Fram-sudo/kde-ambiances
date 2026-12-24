#!/usr/bin/env bash
# Écran verrouillé des ambiances. KDE le prend dans un « paquet » à nous, qui ne contient que ça ; le
# reste du bureau garde le paquet de Plasma. Si l'écran ne se charge pas, KDE montre son écran de secours.
#   essai       : dans une fenêtre, sans rien verrouiller (ferme-la avec Alt+F4)
#   activer     : pour de vrai, à la prochaine ouverture de session
#   desactiver  : remet celui de KDE, à la prochaine ouverture de session
#   poser, retirer : utilisés par l'installeur et le désinstalleur
set -uo pipefail
P="$HOME/.local/share/plasma/shells/fr.framana.ambiances"
D="$HOME/.config/systemd/user/plasma-kwin_wayland.service.d/ambiances-verrou.conf"
greet=$(ls /usr/lib/kscreenlocker_greet /usr/lib/*/libexec/kscreenlocker_greet /usr/libexec/kscreenlocker_greet 2>/dev/null | head -1)
case "${1:-etat}" in
  poser)
    here="$(cd "$(dirname "$0")" && pwd)"
    rm -rf "$P"; mkdir -p "$(dirname "$P")"; cp -r "$here/verrou" "$P"
    L="$P/contents/lockscreen"
    cp -f "$here/module/shell/Icons.js" "$here/wallpaper/contents/ui/DesktopClock.qml" "$here/wallpaper/contents/ui/Ambiances.js" "$L/" ;;
  essai)
    [ -n "$greet" ] || { echo "kscreenlocker_greet introuvable."; exit 1; }
    echo "Une fenêtre s'ouvre. Tape ton mot de passe pour voir la fin, ou ferme-la avec Alt+F4. Ta session n'est pas verrouillée."
    PLASMA_DEFAULT_SHELL=fr.framana.ambiances "$greet" --testing 2>&1 | grep -i "fr.framana\|lockscreen\|failed to load" ;;
  activer)
    [ -f "$P/contents/lockscreen/LockScreen.qml" ] || { echo "Écran pas installé : relance ./module-installer.sh"; exit 1; }
    s=$(kreadconfig6 --file plasmashellrc --group Shell --key ShellPackage 2>/dev/null)
    [ -z "$s" ] || echo "Attention : plasmashellrc impose déjà « $s », KDE risque d'ignorer notre écran."
    mkdir -p "$(dirname "$D")"; printf '[Service]\nEnvironment=PLASMA_DEFAULT_SHELL=fr.framana.ambiances\n' > "$D"
    systemctl --user daemon-reload; echo "C'est prêt : actif à ta prochaine ouverture de session." ;;
  desactiver) rm -f "$D"; rmdir "$(dirname "$D")" 2>/dev/null; systemctl --user daemon-reload; echo "Celui de KDE revient à ta prochaine ouverture de session." ;;
  retirer) rm -f "$D"; rmdir "$(dirname "$D")" 2>/dev/null; systemctl --user daemon-reload; rm -rf "$P" ;;
  etat) if [ -f "$D" ]; then echo "Écran verrouillé des ambiances : activé"; else echo "Écran verrouillé des ambiances : pas activé (« ambiance verrou essai » pour le voir)"; fi ;;
  *) echo "usage : ambiance verrou essai | activer | desactiver | etat"; exit 1 ;;
esac
