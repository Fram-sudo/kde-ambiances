# Quel système ? Lu par les scripts d'installation (source). Tout ce qui est propre à un système est dans systemes/<nom>/ :
#   systeme.sh          ses paquets, son écran de connexion, son retrait
#   systeme.py          ses mises à jour et ses modes de puissance, pour le centre de contrôle
#   ambiance-connexion  les couleurs de son écran de connexion
#   install.sh          sa commande d'installation, qui refuse les autres systèmes
# Le reste du dépôt est commun : le thème est le même partout.
quel_systeme() {
  if [ -n "${AMBIANCES_FORCER:-}" ]; then echo "$AMBIANCES_FORCER"     # pour les essais
  elif [ -d /var/lib/pacman/local ]; then echo arch
  elif grep -qiE '^(ID|NAME|PRETTY_NAME)=.*tuxedo' /etc/os-release 2>/dev/null && [ -f /var/lib/dpkg/status ]; then echo tuxedo; fi
}
SYSTEME=$(quel_systeme)
[ -n "$SYSTEME" ] && [ -f "systemes/$SYSTEME/systeme.sh" ] || { echo "Ambiances n'est pas prévu pour ce système. Il marche sur Arch et ses dérivées, et sur TUXEDO OS."; exit 1; }
. "systemes/$SYSTEME/systeme.sh"
