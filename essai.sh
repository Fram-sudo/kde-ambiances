#!/usr/bin/env bash
# Essayer cette version sans risque : on garde une copie complète de ce que tu as, puis on installe.
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/refs/heads/version/4.0.0/essai.sh)"
# Lancé depuis le web, il passe ton dépôt local sur la branche de cette version ; « ambiance update » la suit
# ensuite. Pour revenir exactement où tu en étais : ./revenir.sh (remet aussi la branche d'avant).
set -euo pipefail
REPO="https://github.com/Fram-sudo/kde-ambiances.git"; BR="version/4.0.0"
here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ ! -f "$here/essai.sh" ] || [ ! -f "$here/module-installer.sh" ]; then
  command -v git >/dev/null || if [ -d /var/lib/pacman/local ]; then sudo pacman -S --needed --noconfirm git; else sudo apt-get update -q; sudo apt-get install -y -q git; fi
  src=$(cat "$HOME/.config/ambiances/source" 2>/dev/null || true)
  [ -n "$src" ] && [ -d "$src/.git" ] || src="$HOME/.local/share/ambiances-src"
  if [ -d "$src/.git" ]; then
    [ -z "$(git -C "$src" status --porcelain --untracked-files=no)" ] || { echo "Il y a des fichiers modifiés dans $src : je n'y touche pas. Range-les (git stash) puis relance."; exit 1; }
    now=$(git -C "$src" rev-parse --abbrev-ref HEAD)
    [ "$now" = "$BR" ] || printf '%s' "$now" > "$HOME/.local/share/ambiances-branche-avant"
    git -C "$src" remote set-branches --add origin "$BR"
    git -C "$src" fetch origin "$BR"
    if git -C "$src" show-ref --verify --quiet "refs/heads/$BR"; then git -C "$src" checkout -q "$BR"; git -C "$src" pull --ff-only
    else git -C "$src" checkout -q -b "$BR" --track "origin/$BR"; fi
  else git clone --depth 1 -b "$BR" "$REPO" "$src"; fi
  exec bash "$src/essai.sh"
fi
cd "$here"
Z="$HOME/.local/share/ambiances-avant.tar.gz"
if [ -d "$HOME/.local/share/ambiances/shell" ] && [ ! -f "$Z" ]; then
  echo "Copie de ta version actuelle..."
  ( cd "$HOME"; l=()
    for f in .local/share/ambiances .local/bin/ambiance .local/bin/ambiance-* .local/bin/ambiances-* .config/ambiances .config/systemd/user/ambiances-*.service \
             .local/share/applications/ambiances-*.desktop .local/share/plasma/look-and-feel/com.framana.ambiances.* .local/share/plasma/wallpapers/com.framana.ambiances.wallpaper \
             .local/share/wallpapers/Ambiances .local/share/plasma/desktoptheme/ambiance-* .local/share/color-schemes/Ambiance*.colors; do [ -e "$f" ] && l+=("$f"); done
    tar -czf "$Z.tmp" "${l[@]}" && mv "$Z.tmp" "$Z" )
  echo "Copie faite : $Z ($(du -h "$Z" | cut -f1))"
fi
src=$(cat "$HOME/.config/ambiances/source" 2>/dev/null || true)
bash ./install.sh
# lancé depuis un dossier sans git (archive) : « ambiance update » continue de suivre ton dépôt
[ -d .git ] || [ -z "$src" ] || printf '%s' "$src" > "$HOME/.config/ambiances/source"
echo
echo "Si quelque chose ne va pas : $(pwd)/revenir.sh remet ta version d'avant."
