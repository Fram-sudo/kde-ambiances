# TUXEDO OS (base Ubuntu 24.04, Plasma 6, SDDM)
# les noms changent un peu d'une version à l'autre : on prend ceux qui existent, « verifier_outils » dit s'il en manque un vrai
PAQUETS=(git curl python3-gi gir1.2-glib-2.0 cava wl-clipboard libnotify-bin libglib2.0-bin pulseaudio-utils kde-cli-tools kdialog ddcutil cliphist
  qt6-svg-plugins qml6-module-qtcore qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-dialogs qml6-module-qtquick-effects
  qml6-module-qtquick-layouts qml6-module-qtquick-shapes qml6-module-qtquick-window qml6-module-qtwebsockets qml6-module-qtwebengine qml6-module-org-kde-ksysguard)
# pour fabriquer Quickshell, absent des dépôts d'Ubuntu 24.04 et de TUXEDO OS
FABRIQUE=(g++ cmake ninja-build pkgconf qt6-base-dev qt6-base-private-dev qt6-declarative-dev qt6-declarative-private-dev qt6-shadertools-dev
  qt6-wayland-dev qt6-wayland-dev-tools qt6-wayland-private-dev libcli11-dev libwayland-dev wayland-protocols libpipewire-0.3-dev libdrm-dev
  libjemalloc-dev libgl-dev libegl-dev libxkbcommon-dev libvulkan-dev spirv-tools)

_propose() { LC_ALL=C apt-cache policy "$1" 2>/dev/null | sed -n 's/^  Candidate: \([0-9][^ ]*\).*/\1/p'; }
_mm() { sed 's/^[0-9]*://; s/^\([0-9]*\.[0-9]*\).*/\1/' <<<"$1"; }     # 6.10.2+dfsg-7~tux1 -> 6.10
# garde, parmi les noms donnés, ceux que les dépôts proposent. Un paquet Qt resté à une ancienne version (son contenu
# a changé de paquet depuis) est écarté : apt refuserait tout le reste à cause de lui
_existe() {
  local p v q; q=$(_mm "$(_propose libqt6core6t64)")
  for p in "$@"; do
    v=$(_propose "$p"); [ -n "$v" ] || continue
    case "$p" in *webengine*) ;; qt6-*|qml6-module-qt*) [ -z "$q" ] || [ "$(_mm "$v")" = "$q" ] || continue ;; esac
    echo "$p"
  done
}
_pose() { [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]; }

# le Quickshell du système suffit s'il est assez récent et si KWin connaît le nouveau flou (Plasma 6.7) ; sinon on fabrique le nôtre
quickshell_du_systeme() {
  local v p
  v=$(LC_ALL=C apt-cache policy quickshell 2>/dev/null | sed -n 's/^  Candidate: \([0-9][^ ]*\).*/\1/p')
  [ -n "$v" ] && dpkg --compare-versions "$v" ge 0.3.0 || return 1
  p=$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1)
  dpkg --compare-versions "${p:-0}" ge 6.7
}

# les paquets à installer, un par ligne
paquets_manquants() {
  local p m=() l=("${PAQUETS[@]}")
  if quickshell_du_systeme; then l+=(quickshell); else l+=("${FABRIQUE[@]}"); fi
  for p in "${l[@]}"; do _pose "$p" || m+=("$p"); done
  [ ${#m[@]} -eq 0 ] || _existe "${m[@]}"
}

# apt peut-il tout installer sans rien retirer du bureau ? (regarde seulement, sans mot de passe)
paquets_possibles() {
  local m s; mapfile -t m < <(paquets_manquants); [ ${#m[@]} -gt 0 ] || return 0
  s=$(LC_ALL=C apt-get -s install --no-install-recommends "${m[@]}" 2>&1) || { sed -n '/unmet dependencies/,$p' <<<"$s"; echo; echo "Versions de Qt proposées :"; for s in libqt6core6t64 "${m[@]}"; do case "$s" in *qt6*|qml6*) echo "  $s $(_propose "$s")" ;; esac; done; echo; echo "apt ne peut pas installer ces paquets, je m'arrête là sans rien changer."; return 1; }
  if grep -q '^Remv ' <<<"$s"; then
    echo "apt voudrait retirer ces paquets, je m'arrête là sans rien changer :"; sed -n 's/^Remv \([^ ]*\).*/  \1/p' <<<"$s"; return 1
  fi
}

paquets_installer() {
  local m
  sudo apt-get update -qq || echo "La liste des paquets n'a pas pu être rafraîchie, je continue avec celle d'avant."
  mapfile -t m < <(paquets_manquants)
  [ ${#m[@]} -gt 0 ] || { echo "Tous les paquets sont déjà là."; return 0; }
  paquets_possibles || return 1
  echo "Installation de ${#m[@]} paquets avec apt (et ce dont ils ont besoin), quelques minutes."
  sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l apt-get install -y -qq -o Dpkg::Use-Pty=0 --no-install-recommends "${m[@]}" >/dev/null
}

# SDDM : son thème prend notre image ; son réglage d'avant est gardé à côté
connexion_image() {
  local t; command -v sddm >/dev/null || return 0
  t=$(cat /usr/lib/sddm/sddm.conf.d/*.conf /etc/sddm.conf.d/*.conf /etc/sddm.conf 2>/dev/null | sed -n 's/^Current=\(.*\)$/\1/p' | tail -1 || true); t="/usr/share/sddm/themes/${t:-breeze}"
  grep -qs '^background=' "$t/theme.conf" || return 0
  [ ! -f "$t/theme.conf.user" ] || grep -qs /usr/local/share/ambiances "$t/theme.conf.user" || sudo cp -f "$t/theme.conf.user" "$t/theme.conf.user.avant-ambiances"
  printf '[General]\ntype=image\nbackground=/usr/local/share/ambiances/connexion.png\n' | sudo tee "$t/theme.conf.user" >/dev/null
}
connexion_retirer() {
  local f H
  for f in /usr/share/sddm/themes/*/theme.conf.user; do
    grep -qs /usr/local/share/ambiances "$f" || continue
    if [ -f "$f.avant-ambiances" ]; then sudo mv -f "$f.avant-ambiances" "$f"; else sudo rm -f "$f"; fi
  done
  H=$(getent passwd sddm | cut -d: -f6)
  if [ -n "$H" ] && sudo grep -qs '^name=ambiance-' "$H/.config/plasmarc"; then
    for f in plasmarc kdeglobals; do if sudo test -f "$H/.config/$f.avant-ambiances"; then sudo mv -f "$H/.config/$f.avant-ambiances" "$H/.config/$f"; else sudo rm -f "$H/.config/$f"; fi; done
  fi
}

# Quickshell, le moteur du dock : fabriqué ici tant que les dépôts ne l'ont pas
moteur_preparer() {
  rm -rf "$S/quickshell"     # rangement de la première 4.10.0
  cp -f systemes/tuxedo/quickshell.sh systemes/tuxedo/flou-kde.patch "$S/"; chmod +x "$S/quickshell.sh"
  if quickshell_du_systeme; then "$S/quickshell.sh" retirer; else "$S/quickshell.sh" fabriquer; fi
  verifier_outils
}
moteur_retirer() { bash systemes/tuxedo/quickshell.sh retirer; rm -f "$S/quickshell.sh" "$S/flou-kde.patch"; }

# après l'installation : ce qui manque vraiment, dit en clair (rien si tout va bien)
verifier_outils() {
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
