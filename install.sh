#!/usr/bin/env bash
# Installe Ambiances sur CachyOS / Arch en une commande :
#   ./install.sh
# 1. fabrique le paquet Arch depuis ce dossier et l'installe avec pacman (dépendances comprises)
# 2. lance « ambiance setup » : photo de ton bureau, puis mise en place
# Tout se défait : « ambiance restore » puis « sudo pacman -R ambiances ».
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

if ! command -v pacman >/dev/null; then
    echo "Ambiances s'installe sur CachyOS ou une autre distribution basée sur Arch." >&2; exit 1
fi
if [[ $EUID -eq 0 ]]; then
    echo "Lance ce script avec ton utilisateur, pas en root (il demandera ton mot de passe quand il faut)." >&2; exit 1
fi

echo "==> Outils de construction"
sudo pacman -S --needed --noconfirm base-devel git >/dev/null

echo "==> Paquet Ambiances (et ses dépendances : Quickshell, cava...)"
rm -rf pkg src ./*.pkg.tar.zst
makepkg -sif --noconfirm
rm -rf pkg src

echo "==> Mise en place sur ton bureau"
ambiance setup "$@"
