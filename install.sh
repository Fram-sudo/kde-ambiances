#!/usr/bin/env bash
# kde-ambiances : installeur. Lance-le depuis le dossier du dépôt, en utilisateur normal (pas en root).
#   ./install.sh --propre   recommandé : sauvegarde, remet KDE au propre, puis installe tout avec
#                           la disposition de la maquette (barre en haut, dock en bas)
#   ./install.sh --panels   installe et remplace seulement tes panneaux (sauvegarde avant)
#   ./install.sh            installe sans toucher à tes panneaux
#   ./install.sh --no-deps  n'installe pas de paquets (tu gères toi-même)
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARE="$HOME/.local/share"
CONF="$HOME/.config/kde-ambiances"
BIN="$HOME/.local/bin"
PANELS=0; DEPS=1; CLEAN=0
for a in "$@"; do case "$a" in --propre|--clean) CLEAN=1; PANELS=1;; --panels) PANELS=1;; --no-deps) DEPS=0;; -h|--help) sed -n '2,8p' "$0"; exit 0;; esac; done

say()  { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  ! \033[0m%s\n' "$*"; }
ok()   { printf '\033[1;32m  ✓ \033[0m%s\n' "$*"; }
kw()   { kwriteconfig6 "$@"; }

[[ $EUID -eq 0 ]] && { echo "Lance ce script avec ton utilisateur, pas en root (sudo sera demandé quand il faut)."; exit 1; }
command -v plasmashell >/dev/null || { echo "KDE Plasma n'est pas installé."; exit 1; }
PV="$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+' | head -1)"
[[ "${PV:-0}" -ge 6 ]] || { echo "Il faut KDE Plasma 6 (trouvé : $(plasmashell --version 2>/dev/null))."; exit 1; }

# ---------------------------------------------------------------- 1. paquets
if [[ $DEPS -eq 1 ]] && command -v pacman >/dev/null; then
    say "Paquets nécessaires (pacman)"
    PKGS=(python ddcutil power-profiles-daemon pacman-contrib wl-clipboard upower libnotify qt6-websockets)
    OPT=(gamemode kdeconnect mangohud spectacle)
    sudo pacman -S --needed --noconfirm "${PKGS[@]}" || warn "Certains paquets n'ont pas pu être installés."
    for p in "${OPT[@]}"; do pacman -Qi "$p" >/dev/null 2>&1 || warn "Optionnel : $p (sudo pacman -S $p)"; done
    # cava : analyse du son pour le halo et le visualiseur
    if ! command -v cava >/dev/null; then
        sudo pacman -S --needed --noconfirm cava 2>/dev/null || { A="$(command -v paru || command -v yay || true)"; [[ -n "$A" ]] && "$A" -S --needed --noconfirm cava; } || warn "cava non installé : le halo ne suivra pas la musique"
    fi
    sudo systemctl enable --now power-profiles-daemon.service >/dev/null 2>&1 || true
    # DDC/CI : module i2c-dev au démarrage
    if ! lsmod | grep -q '^i2c_dev'; then sudo modprobe i2c-dev || true; fi
    echo i2c-dev | sudo tee /etc/modules-load.d/i2c-dev.conf >/dev/null
    # Cartes mères MSI : capteurs et ventilateurs (pilote nct6687d, AUR)
    if grep -qi "Micro-Star" /sys/class/dmi/id/board_vendor 2>/dev/null; then
        AUR="$(command -v paru || command -v yay || true)"
        if [[ -n "$AUR" ]]; then "$AUR" -S --needed --noconfirm nct6687d-dkms-git || warn "nct6687d : à installer à la main (AUR)"
        else warn "Carte MSI : installe nct6687d-dkms-git (AUR) pour lire les ventilateurs"; fi
    fi
    if pacman -Qi obs-studio >/dev/null 2>&1 && ! command -v obs-cmd >/dev/null; then warn "OBS détecté : installe obs-cmd (AUR) pour la tuile OBS"; fi
    ok "Paquets"
fi

# ---------------------------------------------------------------- 1 bis. remise au propre (--propre)
if [[ $CLEAN -eq 1 ]]; then
    say "Remise au propre de KDE (tout est sauvegardé avant)"
    STAMP="$(date +%Y%m%d-%H%M%S)"
    BK="$HOME/.local/share/kde-ambiances-sauvegardes/$STAMP"
    mkdir -p "$BK"
    ( cd "$HOME" && tar czf "$BK/config-kde.tar.gz" --ignore-failed-read \
        .config/kdeglobals .config/kwinrc .config/kscreenlockerrc .config/plasma-org.kde.plasma.desktop-appletsrc \
        .config/plasmashellrc .config/kglobalshortcutsrc .config/konsolerc .config/plasmanotifyrc .config/kcminputrc \
        .config/gamemode.ini .local/share/konsole 2>/dev/null ) || true
    # on garde l'adresse de la toute première sauvegarde : c'est ton bureau d'origine
    BKR="$HOME/.local/share/kde-ambiances-sauvegardes"
    [[ ! -f "$BKR/originale" && -f "$BKR/derniere" ]] && mv "$BKR/derniere" "$BKR/originale"
    [[ -f "$BKR/originale" ]] || echo "$BK" > "$BKR/originale"
    ok "Réglages KDE sauvegardés dans $BK"
    # icônes du Bureau : mises de côté (rien n'est supprimé)
    DESK="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
    if [[ -d "$DESK" && "$DESK" != "$HOME" ]] && [[ -n "$(ls -A "$DESK" 2>/dev/null)" ]]; then
        mkdir -p "$BK/Bureau"
        mv "$DESK"/* "$DESK"/.[!.]* "$BK/Bureau/" 2>/dev/null || true
        ok "Contenu du Bureau déplacé dans $BK/Bureau"
    fi
    # panneaux et widgets : Plasma repart de zéro
    systemctl --user stop plasma-plasmashell 2>/dev/null || pkill plasmashell || true
    sleep 1
    rm -f "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" "$HOME/.config/plasmashellrc"
    systemctl --user start plasma-plasmashell 2>/dev/null || (setsid plasmashell >/dev/null 2>&1 &)
    for i in $(seq 1 30); do gdbus introspect --session --dest org.kde.plasmashell --object-path /PlasmaShell >/dev/null 2>&1 && break; sleep 1; done
    sleep 3
    ok "Panneaux et widgets remis à zéro"
    echo "   Pour revenir en arrière : voir README, section « Revenir en arrière »."
fi

# ---------------------------------------------------------------- 2. scripts et données
say "Scripts et données"
mkdir -p "$BIN" "$SHARE/kde-ambiances" "$CONF"
cp -r "$HERE/ambiances" "$HERE/shared" "$SHARE/kde-ambiances/"
install -m 755 "$HERE"/bin/* "$BIN/"
ok "ambiance, ambiance-mode, ambiance-detect, ambiance-helper dans $BIN"
case ":$PATH:" in *":$BIN:"*) ;; *) warn "$BIN n'est pas dans ton PATH (fish : fish_add_path ~/.local/bin)";; esac

# ---------------------------------------------------------------- 3. polices (Google Fonts, licence OFL)
say "Polices des ambiances"
FDIR="$SHARE/fonts/kde-ambiances"; mkdir -p "$FDIR"
GF="https://github.com/google/fonts/raw/main/ofl"
FONTS=(
  "quicksand/Quicksand[wght].ttf" "nunito/Nunito[wght].ttf" "outfit/Outfit[wght].ttf"
  "chakrapetch/ChakraPetch-Regular.ttf" "chakrapetch/ChakraPetch-Medium.ttf" "chakrapetch/ChakraPetch-SemiBold.ttf" "chakrapetch/ChakraPetch-Bold.ttf"
  "inter/Inter[opsz,wght].ttf" "spacegrotesk/SpaceGrotesk[wght].ttf"
  "zenkakugothicnew/ZenKakuGothicNew-Regular.ttf" "zenkakugothicnew/ZenKakuGothicNew-Medium.ttf" "zenkakugothicnew/ZenKakuGothicNew-Bold.ttf"
  "shipporimincho/ShipporiMincho-Regular.ttf" "shipporimincho/ShipporiMincho-SemiBold.ttf" "shipporimincho/ShipporiMincho-Bold.ttf"
)
for f in "${FONTS[@]}"; do
  out="$FDIR/$(basename "$f")"
  [[ -s "$out" ]] && continue
  url="$GF/$f"; url="${url//\[/%5B}"; url="${url//\]/%5D}"; url="${url//,/%2C}"
  curl -gfsSL --retry 2 -o "$out" "$url" 2>/dev/null || { rm -f "$out"; warn "Police non téléchargée : $(basename "$f")"; }
done
fc-cache -f "$FDIR" >/dev/null 2>&1 || true
ok "Polices"

# ---------------------------------------------------------------- 4. thèmes
say "Couleurs, styles Plasma, curseurs, Konsole"
mkdir -p "$SHARE/color-schemes" "$SHARE/plasma/desktoptheme" "$SHARE/icons" "$SHARE/konsole"
cp "$HERE"/themes/color-schemes/*.colors "$SHARE/color-schemes/"
cp -r "$HERE"/themes/desktoptheme/* "$SHARE/plasma/desktoptheme/"
cp -a "$HERE"/themes/cursors/* "$SHARE/icons/"
cp "$HERE"/themes/konsole/*.colorscheme "$SHARE/konsole/"
kw --file konsolerc --group "Desktop Entry" --key DefaultProfile "Ambiance.profile"
ok "Thèmes"

# ---------------------------------------------------------------- 5. paquets Plasma (fond, widget, verrouillage, KWin)
say "Fond d'écran animé, centre de contrôle, écran de verrouillage, effets KWin"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
pkg() {   # pkg <type> <dossier source> <id> <dossier ui où copier le partagé ou ->
    local type="$1" src="$2" id="$3" ui="$4"
    rm -rf "$TMP/$id"; cp -r "$src" "$TMP/$id"
    if [[ "$ui" != "-" ]]; then cp "$HERE"/shared/*.qml "$HERE/shared/Ambiances.js" "$TMP/$id/$ui/"; fi
    kpackagetool6 -t "$type" -u "$TMP/$id" >/dev/null 2>&1 || kpackagetool6 -t "$type" -i "$TMP/$id" >/dev/null
}
pkg Plasma/Wallpaper  "$HERE/wallpaper/com.framana.ambiances.wallpaper"   com.framana.ambiances.wallpaper contents/ui
pkg Plasma/Applet     "$HERE/plasmoid/com.framana.controlcentre"           com.framana.controlcentre        contents/ui
pkg Plasma/Applet     "$HERE/plasmoid/com.framana.dock"                    com.framana.dock                 contents/ui
pkg Plasma/Applet     "$HERE/plasmoid/com.framana.desktops"                com.framana.desktops             contents/ui
pkg Plasma/Applet     "$HERE/plasmoid/com.framana.status"                  com.framana.status               contents/ui
pkg Plasma/LookAndFeel "$HERE/lockscreen/com.framana.ambiances"            com.framana.ambiances            contents/lockscreen
pkg KWin/Script       "$HERE/kwin/ambiances-video"                         ambiances-video                  -
pkg KWin/Effect       "$HERE/kwin/ambiances-entree"                        ambiances-entree                 -
kw --file kwinrc --group Plugins --key ambiances-videoEnabled true
kw --file kwinrc --group Plugins --key ambiances-entreeEnabled true
kw --file kwinrc --group Plugins --key mouseclickEnabled true
kw --file kwinrc --group Effect-mouseclick --key AnimationDuration 300
kw --file kwinrc --group Effect-mouseclick --key RingCount 1
kw --file kscreenlockerrc --group Greeter --key Theme com.framana.ambiances
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null 2>&1 || true
ok "Paquets Plasma"

# ---------------------------------------------------------------- 6. modes automatiques
say "Modes automatiques (GameMode, vidéo plein écran, Travail en semaine)"
mkdir -p "$HOME/.config/systemd/user"
cp "$HERE"/systemd/* "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now ambiance-travail-on.timer ambiance-travail-off.timer >/dev/null 2>&1 || true
systemctl --user enable --now ambiance-audio.service >/dev/null 2>&1 || warn "Service audio (halo qui suit la musique) non démarré"
GM="$HOME/.config/gamemode.ini"
if ! grep -q "ambiance-mode" "$GM" 2>/dev/null; then
    if grep -q '^\[custom\]' "$GM" 2>/dev/null; then
        warn "gamemode.ini a déjà une section [custom] : ajoute à la main start=$BIN/ambiance-mode auto jeu on / end=$BIN/ambiance-mode auto jeu off"
    else
        printf '\n[custom]\nstart=%s auto jeu on\nend=%s auto jeu off\n' "$BIN/ambiance-mode" "$BIN/ambiance-mode" >> "$GM"
    fi
fi
ok "Modes"

# ---------------------------------------------------------------- 7. raccourcis
say "Raccourcis (Meta+J mode suivant, Meta+Maj+A ambiance suivante, Meta+Espace recherche)"
APPS="$SHARE/applications"; mkdir -p "$APPS"
cat > "$APPS/ambiance-mode-next.desktop" <<D
[Desktop Entry]
Type=Application
Name=Mode suivant (Ambiances)
Exec=$BIN/ambiance-mode next
Icon=preferences-system
NoDisplay=true
X-KDE-Shortcuts=Meta+J
D
cat > "$APPS/ambiance-next.desktop" <<D
[Desktop Entry]
Type=Application
Name=Ambiance suivante
Exec=$BIN/ambiance next
Icon=preferences-desktop-theme
NoDisplay=true
X-KDE-Shortcuts=Meta+Shift+A
D
kw --file kglobalshortcutsrc --group services --group ambiance-mode-next.desktop --key _launch "Meta+J"
kw --file kglobalshortcutsrc --group services --group ambiance-next.desktop --key _launch "Meta+Shift+A"
kw --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch "Meta+Space	Alt+Space"
ok "Raccourcis (actifs après une reconnexion)"

# ---------------------------------------------------------------- 8. détection + ambiance par défaut
say "Détection du matériel"
"$BIN/ambiance-detect" || warn "Détection incomplète"
"$BIN/ambiance-mode" config >/dev/null

if [[ $PANELS -eq 1 ]]; then
    say "Disposition de la maquette (barre en haut, dock en bas)"
    [[ $CLEAN -eq 0 ]] && cp "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" "$CONF/panels-backup.appletsrc" 2>/dev/null && ok "Ancienne disposition sauvegardée dans $CONF/panels-backup.appletsrc"
    L=()
    for d in firefox.desktop org.mozilla.firefox.desktop firefox-developer-edition.desktop org.kde.dolphin.desktop org.kde.konsole.desktop discord.desktop vesktop.desktop steam.desktop com.obsproject.Studio.desktop spotify.desktop systemsettings.desktop; do
        for dir in /usr/share/applications "$SHARE/applications" /var/lib/flatpak/exports/share/applications "$SHARE/flatpak/exports/share/applications"; do [[ -f "$dir/$d" ]] && { L+=("applications:$d"); break; }; done
    done
    JSL="$(printf '"%s",' "${L[@]}")"; JSL="[${JSL%,}]"
    gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript \
        "$(sed "s|__LAUNCHERS__|$JSL|" "$HERE/layout/panels.js")" >/dev/null && ok "Panneaux créés"
    # 4 bureaux virtuels, comme la maquette
    for i in 1 2 3 4; do
        n="$(gdbus call --session --dest org.kde.KWin --object-path /VirtualDesktopManager --method org.freedesktop.DBus.Properties.Get org.kde.KWin.VirtualDesktopManager count 2>/dev/null | grep -oE '[0-9]+' | tail -1)"
        [[ -z "$n" || "$n" -ge 4 ]] && break
        gdbus call --session --dest org.kde.KWin --object-path /VirtualDesktopManager --method org.kde.KWin.VirtualDesktopManager.createDesktop "$n" "Bureau $((n + 1))" >/dev/null 2>&1 || break
    done
    sleep 3
    systemctl --user stop plasma-plasmashell 2>/dev/null || true
    sleep 1
    # zone de notification : seulement les icônes des applis (Discord, Steam...) ; le Wi-Fi, le son
    # et les notifications sont déjà dans la pastille de droite
    python3 "$HERE/tools/tray.py" && ok "Zone de notification allégée"
    systemctl --user start plasma-plasmashell 2>/dev/null || true
    for i in $(seq 1 30); do gdbus introspect --session --dest org.kde.plasmashell --object-path /PlasmaShell >/dev/null 2>&1 && break; sleep 1; done
    sleep 3
fi

say "Ambiance par défaut"
"$BIN/ambiance" set "$("$BIN/ambiance" default)"
systemctl --user restart plasma-plasmashell 2>/dev/null || true

echo
say "C'est installé."
echo "   - Déconnecte-toi et reconnecte-toi une fois (raccourcis, curseur, effets KWin)."
echo "   - Un souci ? Lance  ambiance-doctor  et envoie ce qu'il affiche."
[[ $PANELS -eq 0 ]] && echo "   - Ajoute le widget « Centre de contrôle Ambiances » à ta barre (clic droit sur la barre > Ajouter des widgets)."
echo "   - Teste l'écran de verrouillage sans risque :  /usr/lib/kscreenlocker_greet --testing"
