#!/usr/bin/env bash
# Ambiances : installation complète en une commande.
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/install.sh)"
# C'est la commande d'Arch et dérivées ; celle de TUXEDO OS est systemes/tuxedo/install.sh.
# Lancé depuis le web, il récupère le dépôt dans ~/.local/share/ambiances-src puis se relance de là.
# Lancé depuis un clone (./install.sh), il installe ce clone. Relancer = mettre à jour.
set -euo pipefail
REPO="https://github.com/Fram-sudo/kde-ambiances.git"; BRANCH="${AMBIANCES_BRANCH:-main}"
SRC="$HOME/.local/share/ambiances-src"
rouge() { printf '\033[31m%s\033[0m\n' "$*"; }
etape() { printf '\n\033[1m%s\033[0m\n' "$*"; }

# récupère la dernière version. Si l'historique du dépôt a été réécrit (mêmes fichiers, commits différents), on se recale dessus ;
# jamais s'il y a des fichiers modifiés ou un commit que le dépôt ne connaît pas
recuperer() { local d="$1" b t
  git -C "$d" pull --ff-only 2>/dev/null && return 0
  b=$(git -C "$d" rev-parse --abbrev-ref HEAD); git -C "$d" fetch -q origin "$b" || { echo "Pas de connexion à GitHub, réessaie plus tard."; return 1; }
  t=$(git -C "$d" rev-parse 'HEAD^{tree}')
  if [ -z "$(git -C "$d" status --porcelain --untracked-files=no)" ] && [[ $'\n'"$(git -C "$d" log FETCH_HEAD --format=%T)"$'\n' == *$'\n'"$t"$'\n'* ]]; then
    git -C "$d" reset -q --hard FETCH_HEAD; echo "Dépôt recalé sur la dernière version."
  else echo "Il y a des changements à toi dans $d : je n'y touche pas. Regarde avec : git -C \"$d\" status"; return 1; fi
}

# ---------------------------------------------------------------- vérifications
[ "$(id -u)" -ne 0 ] || { rouge "Lance-le avec ton compte, pas avec sudo : il demandera le mot de passe quand il le faut."; exit 1; }
RAW="https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/$BRANCH"
if [ -n "${AMBIANCES_FORCER:-}" ]; then SYS="$AMBIANCES_FORCER"; elif [ -d /var/lib/pacman/local ]; then SYS=arch
elif grep -qiE '^(ID|NAME|PRETTY_NAME)=.*tuxedo' /etc/os-release 2>/dev/null; then SYS=tuxedo
else rouge "Ambiances marche sur Arch et ses dérivées (CachyOS, EndeavourOS, Manjaro…) et sur TUXEDO OS. Je ne reconnais pas ce système, je ne touche à rien."; exit 1; fi
v=$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)
[ "${v:-0}" -ge 6 ] || { rouge "Il faut KDE Plasma 6 (trouvé : ${v:-aucun})."; exit 1; }
[ "${XDG_SESSION_TYPE:-}" = wayland ] || { rouge "Ouvre une session Plasma (Wayland) puis relance. Session actuelle : ${XDG_SESSION_TYPE:-inconnue}."; exit 1; }

# ---------------------------------------------------------------- dépôt
here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -z "$here" ] || [ ! -f "$here/installer.sh" ] || [ ! -f "$here/module-installer.sh" ]; then
  # chaque système a sa commande : celle-ci, lancée depuis le web, est celle d'Arch
  [ "$SYS" = "${AMBIANCES_POUR:-arch}" ] || { rouge "Cette commande est pour Arch, et tu es sur TUXEDO OS. La tienne est :"; echo "  bash -c \"\$(curl -fsSL $RAW/systemes/tuxedo/install.sh)\""; exit 1; }
  command -v git >/dev/null || if [ "$SYS" = arch ]; then sudo pacman -S --needed --noconfirm git; else sudo apt-get update -qq; sudo apt-get install -y -q git; fi
  if [ -d "$SRC/.git" ]; then etape "Mise à jour du dépôt"; recuperer "$SRC"
  else etape "Téléchargement du dépôt"; git clone --depth 1 -b "$BRANCH" "$REPO" "$SRC"; fi
  exec bash "$SRC/install.sh"
fi
cd "$here"
# avant de toucher à quoi que ce soit : est-ce que tout ce qu'il faut peut s'installer ici ?
. ./systeme.sh; paquets_possibles || exit 1

etape "Ambiances $(cat VERSION 2>/dev/null)"
echo "Base : couleurs, styles, curseurs, polices, fonds animés, écran de chargement"
./installer.sh
echo
echo "Module : dock, pilules du haut, centre de contrôle (demande le mot de passe pour les paquets)"
./module-installer.sh
mkdir -p "$HOME/.config/ambiances"; [ ! -e "$here/.git" ] || printf '%s' "$here" > "$HOME/.config/ambiances/source"   # une version remise n'est pas le dépôt
cp -f VERSION "$HOME/.local/share/ambiances/VERSION"
[ ! -e "$here/.git" ] || "$HOME/.local/bin/ambiance-maj" garder || true   # de quoi revenir en arrière
etape "C'est installé."
echo "Déconnecte-toi puis reconnecte-toi pour que tout soit actif."
echo
echo "Le thème est ici : $here"
echo "  Meta + /             tous les raccourcis"
echo "  ambiance infos       la version et l'emplacement de chaque dossier"
echo "  ambiance aide        toutes les commandes"
echo "  ambiance update      mettre à jour (ou dans le centre de contrôle : Réglages > Mises à jour)"
echo "  ambiance retour      remettre la version d'avant"
echo "  ambiance uninstall   tout retirer"
