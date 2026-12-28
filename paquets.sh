# Ambiances : tout ce qui change d'un système à l'autre pour les paquets. Lu par les scripts d'installation (source).
# Arch et dérivées : pacman. Debian, Ubuntu et dérivées (TUXEDO OS, KDE neon, Kubuntu) : apt.
if [ -d /var/lib/pacman/local ]; then FAMILLE=arch
elif [ -f /var/lib/dpkg/status ] && command -v apt-get >/dev/null; then FAMILLE=debian
else FAMILLE=""; fi

if [ "$FAMILLE" = arch ]; then
  PAQUETS=(quickshell cava python-gobject qt6-websockets qt6-webengine wl-clipboard libnotify kde-cli-tools ddcutil cliphist)
else
  # les noms changent un peu d'une version à l'autre : on prend ceux qui existent, « verifier_outils » dit s'il en manque un vrai
  PAQUETS=(git curl python3-gi gir1.2-glib-2.0 cava wl-clipboard libnotify-bin libglib2.0-bin pulseaudio-utils kde-cli-tools kdialog ddcutil cliphist
    qt6-svg-plugins qml6-module-qtcore qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-dialogs qml6-module-qtquick-effects
    qml6-module-qtquick-layouts qml6-module-qtquick-shapes qml6-module-qtquick-window qml6-module-qtwebsockets qml6-module-qtwebengine qml6-module-org-kde-ksysguard)
  # pour fabriquer Quickshell, absent des dépôts d'Ubuntu 24.04 et de TUXEDO OS
  FABRIQUE=(g++ cmake ninja-build pkgconf qt6-base-dev qt6-base-private-dev qt6-declarative-dev qt6-declarative-private-dev qt6-shadertools-dev
    qt6-wayland-dev qt6-wayland-dev-tools qt6-wayland-private-dev libcli11-dev libwayland-dev wayland-protocols libpipewire-0.3-dev libdrm-dev
    libjemalloc-dev libgl-dev libegl-dev libxkbcommon-dev libvulkan-dev spirv-tools)
fi

_existe() {   # garde, parmi les noms donnés, ceux que les dépôts proposent
  local p; for p in "$@"; do LC_ALL=C apt-cache policy "$p" 2>/dev/null | grep '^  Candidate: [^(]' >/dev/null && echo "$p"; done; return 0
}
_pose() { [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]; }

# le Quickshell du système suffit s'il est assez récent et si KWin connaît le nouveau flou (Plasma 6.7) ; sinon on fabrique le nôtre
quickshell_du_systeme() {
  [ "$FAMILLE" = debian ] || return 0
  local v p
  v=$(LC_ALL=C apt-cache policy quickshell 2>/dev/null | sed -n 's/^  Candidate: \([0-9][^ ]*\).*/\1/p')
  [ -n "$v" ] && dpkg --compare-versions "$v" ge 0.3.0 || return 1
  p=$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1)
  dpkg --compare-versions "${p:-0}" ge 6.7
}

# les paquets à installer, un par ligne
paquets_manquants() {
  if [ "$FAMILLE" = arch ]; then pacman -T "${PAQUETS[@]}" 2>/dev/null || true; return 0; fi
  local p m=() l=("${PAQUETS[@]}")
  if quickshell_du_systeme; then l+=(quickshell); else l+=("${FABRIQUE[@]}"); fi
  for p in "${l[@]}"; do _pose "$p" || m+=("$p"); done
  [ ${#m[@]} -eq 0 ] || _existe "${m[@]}"
}

# apt peut-il tout installer sans rien retirer du bureau ? (regarde seulement, sans mot de passe)
paquets_possibles() {
  [ "$FAMILLE" = debian ] || return 0
  local m s; mapfile -t m < <(paquets_manquants); [ ${#m[@]} -gt 0 ] || return 0
  s=$(LC_ALL=C apt-get -s install --no-install-recommends "${m[@]}" 2>&1) || { tail -15 <<<"$s"; echo; echo "apt ne peut pas installer ces paquets, je m'arrête là sans rien changer."; return 1; }
  if grep -q '^Remv ' <<<"$s"; then
    echo "apt voudrait retirer ces paquets, je m'arrête là sans rien changer :"; sed -n 's/^Remv \([^ ]*\).*/  \1/p' <<<"$s"; return 1
  fi
}

paquets_installer() {
  if [ "$FAMILLE" = arch ]; then sudo pacman -S --needed --noconfirm "${PAQUETS[@]}"; return; fi
  local m
  sudo apt-get update -qq || echo "La liste des paquets n'a pas pu être rafraîchie, je continue avec celle d'avant."
  mapfile -t m < <(paquets_manquants)
  [ ${#m[@]} -gt 0 ] || { echo "Tous les paquets sont déjà là."; return 0; }
  paquets_possibles || return 1
  echo "Installation de ${#m[@]} paquets avec apt (et ce dont ils ont besoin), quelques minutes."
  sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l apt-get install -y -qq -o Dpkg::Use-Pty=0 --no-install-recommends "${m[@]}" >/dev/null
}

# après l'installation : ce qui manque vraiment, dit en clair (rien si tout va bien)
verifier_outils() {
  [ "$FAMILLE" = debian ] || return 0
  local c m d ok
  for c in cava:"effets sur la musique" cliphist:"historique du presse-papiers" wl-copy:"presse-papiers" notify-send:"notifications des clés USB" gdbus:"lien avec KDE" pactl:"son"; do
    command -v "${c%%:*}" >/dev/null || echo "Il manque ${c%%:*} (${c#*:})."
  done
  python3 -c 'from gi.repository import Gio' 2>/dev/null || echo "Il manque python3-gi (lien avec les fenêtres)."
  for m in QtQuick QtQuick/Effects QtQuick/Shapes QtQuick/Dialogs QtWebSockets QtWebEngine org/kde/ksysguard/sensors; do
    ok=0; for d in /usr/lib/*/qt6/qml /usr/lib/qt6/qml; do [ -f "$d/$m/qmldir" ] && ok=1; done
    [ $ok = 1 ] || echo "Il manque le module QML ${m//\//.}."
  done
}
