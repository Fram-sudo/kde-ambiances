# Ambiances v3

Thème KDE Plasma 6 pour CachyOS : 9 ambiances (Sakura, Forêt, Néon, Encre, Lo-fi, Golden hour, Course de rue, Abysses, Aurore).

Tout s'installe dans ton dossier personnel. Seul le module (partie B) installe quelques paquets avec sudo.

## Ce que contient le dépôt

| Partie | Contenu | Installer | Retirer |
|---|---|---|---|
| A. Base | couleurs, style Plasma, curseurs, thèmes globaux, écran de démarrage, fond animé, polices, verrouillage, images de connexion | `./installer.sh` | `./desinstaller.sh` |
| B. Module | dock du bas, 3 pastilles du haut, centre de contrôle | `./module-installer.sh` | `./module-retirer.sh` |

Changer d'ambiance : `./appliquer.sh sakura` (ou foret, neon, encre, lofi, golden, course, abysses, aurore).

## Test pas à pas

Ouvre Konsole et tape `bash` avant les commandes.

### 0. Filet de sécurité

```
sudo snapper -c root create -d "avant test ambiances" --userdata important=yes
```

### 1. Récupérer le dépôt

```
cd ~ && git clone -b v3 https://github.com/Fram-sudo/kde-ambiances.git ambiances-v3
cd ~/ambiances-v3
```
Plus tard, pour récupérer une mise à jour : `cd ~/ambiances-v3 && git pull`, puis relance l'installeur concerné.

### 2. Base (partie A)

```
./installer.sh
./appliquer.sh sakura
```
À vérifier :
- [ ] le fond d'écran animé s'affiche avec l'heure
- [ ] Dolphin et les Paramètres système ont les couleurs Sakura
- [ ] `./appliquer.sh neon` puis `./appliquer.sh encre` changent bien tout
- [ ] Meta+L verrouille : fond de l'ambiance, le mot de passe marche
- [ ] après déconnexion/reconnexion : écran de démarrage de l'ambiance, bon curseur

Écran de connexion (à faire une fois) : Paramètres système > Écran de connexion > fond d'écran = image de `~/.local/share/wallpapers/Ambiances/`, puis "Appliquer les paramètres de Plasma".

**Valide la base avant de passer au module.**

### 3. Module (partie B)

```
./module-installer.sh
```
Puis déconnecte-toi et reconnecte-toi.

À vérifier :
- [ ] 3 pastilles en haut, la barre des tâches Plasma a disparu
- [ ] le dock se cache en bas et revient quand le curseur touche le bord
- [ ] les icônes grossissent sous le curseur, Firefox se lance depuis le dock
- [ ] Meta+C ouvre le centre de contrôle, Échap le ferme
- [ ] changer d'ambiance depuis le centre de contrôle change tout
- [ ] Meta seul ouvre la recherche
- [ ] en jeu plein écran, rien ne passe par-dessus

## Revenir en arrière

| Problème | Solution |
|---|---|
| Le module ne te plaît pas ou bugue | `cd ~/ambiances-v3 && ./module-retirer.sh` : ta barre des tâches revient |
| La base ne te plaît pas | `./desinstaller.sh` : retour à Breeze sombre |
| Bureau vide, plus de barre ni de dock | Alt+Espace ouvre la recherche, tape `konsole`, puis `~/ambiances-v3/module-retirer.sh` |
| Écran verrouillé qui n'accepte pas le mot de passe | Ctrl+Alt+F3, connecte-toi en texte, `loginctl unlock-sessions`, puis Ctrl+Alt+F1 (ou F2) |
| Session graphique cassée | Ctrl+Alt+F3, connecte-toi, `bash ~/ambiances-v3/module-retirer.sh; bash ~/ambiances-v3/desinstaller.sh; sudo reboot` |
| Système qui ne démarre plus | menu Limine au démarrage > Snapshots > "avant test ambiances", puis Btrfs Assistant > Restore |

Pour les problèmes, envoie une photo et la sortie de :
```
systemctl --user status ambiances-shell ambiances-bridge --no-pager | tail -20
journalctl --user -u ambiances-shell -n 30 --no-pager
```
