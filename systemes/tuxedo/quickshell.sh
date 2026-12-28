#!/usr/bin/env bash
# Fabrique Quickshell (le moteur du dock et des pastilles) quand le système ne le propose pas, sans mot de passe
# et dans ton dossier personnel : ~/.local/lib/ambiances/quickshell
#   quickshell.sh besoin      dit oui s'il faut le fabriquer (jamais fait, ou Qt a changé), non sinon
#   quickshell.sh fabriquer   le fabrique s'il le faut ; celui d'avant reste en place tant que le nouveau ne marche pas
#   quickshell.sh retirer
set -euo pipefail
PATH="$PATH:/usr/sbin:/sbin"     # ldconfig y est, et le service qui lance le dock ne regarde pas là
V=0.3.0; COMMIT=59e9c47b0eb48a9e4bcf9631fa062ee939bd2e83; CORRECTIF=1
DEPOT="https://github.com/quickshell-mirror/quickshell.git"
D="${HOME:?}/.local/lib/ambiances/quickshell"; SRC="${HOME:?}/.cache/ambiances/quickshell-src"; T="${HOME:?}/.cache/ambiances/quickshell-build"
ici="$(cd "$(dirname "$0")" && pwd)"; PATCH="$ici/flou-kde.patch"
# version de Qt en place : Quickshell dépend de ses parties internes, il faut le refaire quand elle change
qt() { local f; f=$(ldconfig -p 2>/dev/null | sed -n 's/.*libQt6Core\.so\.6 .*=> //p' | head -1); [ -n "$f" ] || { echo inconnue; return; }; basename "$(readlink -f "$f")" | sed 's/.*\.so\.//'; }
marque() { echo "$V-$CORRECTIF qt$(qt)"; }
besoin() { [ "$(cat "$D/marque" 2>/dev/null)" != "$(marque)" ] || [ ! -x "$D/bin/quickshell" ]; }

case "${1:-}" in
  besoin) if besoin; then echo oui; else echo non; fi ;;
  retirer) for n in qs quickshell; do if [ "$(readlink "$HOME/.local/bin/$n" 2>/dev/null)" = "$D/bin/$n" ]; then rm -f "$HOME/.local/bin/$n"; fi; done
           rm -rf "$D" "$SRC" "$T"; rmdir "$HOME/.local/lib/ambiances" 2>/dev/null || true ;;
  fabriquer)
    if ! besoin; then echo "Quickshell $V est déjà prêt."; exit 0; fi
    # une seule fabrication à la fois (l'ouverture de session peut la lancer aussi)
    mkdir -p "$HOME/.cache/ambiances" "$HOME/.local/bin" "$(dirname "$D")"; exec 9>"$HOME/.cache/ambiances/quickshell.lock"; flock 9
    besoin || exit 0
    J="$HOME/.cache/ambiances/quickshell.log"; : > "$J"
    rate() { echo "La fabrication de Quickshell a échoué ($1). Le détail est dans $J :"; grep -iE "error|not found|could not" "$J" | head -8 || true; tail -4 "$J"; exit 1; }
    echo "Fabrication de Quickshell $V pour Qt $(qt) : 2 à 10 minutes selon le PC, une seule fois tant que Qt ne change pas."
    if [ "$(git -C "$SRC" rev-parse HEAD 2>/dev/null)" != "$COMMIT" ]; then
      rm -rf "$SRC"; git clone -q --depth 1 -b "v$V" "$DEPOT" "$SRC" >>"$J" 2>&1 || rate "téléchargement"
      [ "$(git -C "$SRC" rev-parse HEAD)" = "$COMMIT" ] || { rm -rf "$SRC"; rate "le code reçu n'est pas celui attendu"; }
    fi
    git -C "$SRC" reset -q --hard "$COMMIT"; git -C "$SRC" clean -qfdx; git -C "$SRC" apply "$PATCH" >>"$J" 2>&1 || rate "correctif du flou"
    rm -rf "$T" "$D.neuf"
    # seulement ce dont Ambiances se sert
    off=(); for o in CRASH_HANDLER HYPRLAND I3 X11 SCREENCOPY SERVICE_GREETD SERVICE_PAM SERVICE_POLKIT SERVICE_UPOWER BLUETOOTH NETWORK; do off+=("-D$o=OFF"); done
    # shellcheck disable=SC2086
    cmake -S "$SRC" -B "$T" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$D.neuf" -DINSTALL_QML_PREFIX=lib/qt6/qml \
      -DDISTRIBUTOR="Ambiances" "${off[@]}" ${AMBIANCES_CMAKE:-} >>"$J" 2>&1 || rate "préparation"
    # un cœur laissé libre, et pas plus d'une tâche par Go de mémoire libre
    n=$(($(nproc) - 1)); g=$(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo); [ "$n" -le "$g" ] || n=$g; [ "$n" -ge 1 ] || n=1
    nice -n 10 cmake --build "$T" -j "$n" 2>&1 | tee -a "$J" | awk -F'[][/]' '/^\[[0-9]+\/[0-9]+\]/{p=int($2*10/$3); if(p>d){d=p; printf "  %d %%\n", p*10; fflush()}}' || rate "compilation"
    cmake --install "$T" >>"$J" 2>&1 || rate "rangement"
    "$D.neuf/bin/quickshell" --version >>"$J" 2>&1 || rate "il ne se lance pas"
    marque > "$D.neuf/marque"
    rm -rf "$D"; mv "$D.neuf" "$D"; ln -sfn "$D/bin/quickshell" "$D/bin/qs"   # le lien d'origine vise le dossier provisoire
    for n in qs quickshell; do ln -sfn "$D/bin/$n" "$HOME/.local/bin/$n"; done
    rm -rf "$T"; echo "Quickshell est prêt." ;;
  *) echo "usage : quickshell.sh besoin | fabriquer | retirer"; exit 1 ;;
esac
