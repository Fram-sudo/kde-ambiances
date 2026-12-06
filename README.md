# Ambiances v3

Thème KDE Plasma 6 pour CachyOS : 12 ambiances (Sakura, Forêt, Néon, Encre, Lo-fi, Golden hour, Course de rue, Abysses, Aurore, Kiku, Hanabi, Chocolat), chacune avec son fond d'écran animé.

Tout s'installe dans ton dossier personnel. Seul le module (partie B) installe quelques paquets avec sudo.

## Ce que contient le dépôt

| Partie | Contenu | Installer | Retirer |
|---|---|---|---|
| A. Base | couleurs, style Plasma, curseurs, thèmes globaux, écran de démarrage, fond animé, polices, verrouillage, images de connexion | `./installer.sh` | `./desinstaller.sh` |
| B. Module | dock du bas, 3 pastilles du haut, centre de contrôle | `./module-installer.sh` | `./module-retirer.sh` |

Changer d'ambiance : `./appliquer.sh sakura` (ou foret, neon, encre, lofi, golden, course, abysses, aurore, kiku, hanabi, chocolat).

## Test pas à pas

Ouvre Konsole et tape `bash` avant les commandes.

> **Pourquoi `bash` ?** Le terminal de CachyOS utilise **fish** par défaut. C'est un shell avec sa propre syntaxe : certaines commandes écrites pour bash, celui de presque tous les tutos Linux, n'y marchent pas ou se comportent autrement (variables, boucles, `<<`, `VAR=x commande`). Taper `bash` ouvre bash dans la même fenêtre, et toutes les commandes de ce guide marchent telles quelles. `exit` te ramène à fish. Les scripts `.sh` du dépôt, eux, se lancent toujours avec bash, quel que soit ton shell.

### 0. Filet de sécurité

```
sudo snapper -c root create -d "avant test ambiances" --userdata important=yes
```

Ce snapshot photographie le système (`/`). Si une installation de paquets casse le démarrage, tu reviens dessus depuis le menu Limine. Il **ne couvre pas ton dossier personnel** (`/home`), où vit le thème : pour le thème, ce sont les scripts de retrait qui servent.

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
- [ ] le fond d'écran animé s'affiche avec l'heure (il faut `qt6-webengine`, installé par le module ; sans lui, l'image fixe de la scène reste affichée)
- [ ] Réglages du centre > Fond d'écran : Animé, Économe ou Fixe ; l'animation se met en pause en plein écran, en jeu et écran verrouillé
- [ ] Dolphin et les Paramètres système ont les couleurs Sakura
- [ ] `./appliquer.sh neon` puis `./appliquer.sh encre` changent bien tout
- [ ] Meta+L verrouille : fond de l'ambiance, le mot de passe marche
- [ ] après déconnexion/reconnexion : écran de démarrage de l'ambiance, bon curseur

Écran de connexion : rien à faire, le module le règle pour qu'il suive l'ambiance. Ne change pas son fond dans les Paramètres, sinon il resterait figé.

**Valide la base avant de passer au module.**

### 3. Module (partie B)

```
./module-installer.sh
```
Puis déconnecte-toi et reconnecte-toi.

À vérifier :
- [ ] la barre des tâches Plasma a disparu ; les 3 pastilles sont rangées en haut
- [ ] souris un quart de seconde sur le bord du haut : seule la pastille au-dessus descend
- [ ] clic gauche sur Wi-Fi, son, musique, cloche : petit panneau ; clic droit : réglages KDE ; molette sur le son : volume par 5
- [ ] l'écran (pastille de droite) écarte les fenêtres, un re-clic les remet ; pastilles et dock restent là
- [ ] le dock se cache en bas et revient quand le curseur reste sur le bord
- [ ] les icônes grossissent sous le curseur, Firefox se lance depuis le dock
- [ ] Meta+C ouvre le centre de contrôle, Échap le ferme
- [ ] Meta+V : historique du presse-papiers
- [ ] une clé USB branchée propose Ouvrir / Éjecter
- [ ] changer d'ambiance depuis le centre de contrôle change tout
- [ ] Meta seul (ou Meta+Espace, Meta+A, le bouton de la pastille de gauche) ouvre le lanceur : épinglés, plus utilisés, tous ; taper cherche ; 12*7 donne 84 ; « Chercher partout » passe à KRunner
- [ ] pastille de gauche : clic sur un numéro = changer de bureau, « + » = nouveau bureau, clic droit = renommer / supprimer, molette = bureau suivant ; au clavier Meta+Ctrl+← → ou Meta+Ctrl+1..4
- [ ] capture depuis le centre (ou Impr, Meta+Maj+S) : le centre n'apparaît pas sur l'image
- [ ] Sakura, Encre, Golden hour, Kiku, Chocolat : le bouton lune/soleil du centre passe en version sombre, même fond d'écran
- [ ] vidéo plein écran : rien ne gêne, le bord du haut ou du bas fait quand même descendre pastilles et dock
- [ ] en jeu plein écran, rien ne descend ; Meta+C, Meta+V, Alt+Tab marchent ; Échap ferme d'abord le centre s'il est ouvert
- [ ] horloges du monde (page Agenda) : heures différentes ; clic droit > Choisir les villes
- [ ] le curseur change avec l'ambiance

## Revenir en arrière

| Problème | Solution |
|---|---|
| Le module ne te plaît pas ou bugue | `cd ~/ambiances-v3 && ./module-retirer.sh` : ta barre des tâches revient |
| La base ne te plaît pas | `./desinstaller.sh` : retour à Breeze sombre |
| Bureau vide, plus de barre ni de dock | Alt+F2 ouvre la recherche KDE, tape `konsole`, puis `~/ambiances-v3/module-retirer.sh` |
| Écran verrouillé qui n'accepte pas le mot de passe | Ctrl+Alt+F3, connecte-toi en texte, `loginctl unlock-sessions`, puis Ctrl+Alt+F1 (ou F2) |
| Session graphique cassée | Ctrl+Alt+F3, connecte-toi, `bash ~/ambiances-v3/module-retirer.sh; bash ~/ambiances-v3/desinstaller.sh; sudo reboot` |
| Système qui ne démarre plus | menu Limine au démarrage > Snapshots > "avant test ambiances", puis Btrfs Assistant > Restore |

Pour les problèmes, envoie une photo et la sortie de :
```
systemctl --user status ambiances-shell ambiances-bridge --no-pager | tail -20
journalctl --user -u ambiances-shell -n 30 --no-pager
```

## Gérer les snapshots

| Action | Commande |
|---|---|
| Voir la liste | `sudo snapper list` |
| Créer un snapshot à garder | `sudo snapper -c root create -d "description" --userdata important=yes` |
| Supprimer un snapshot | `sudo snapper delete 12` (son numéro dans la liste) |
| Supprimer plusieurs | `sudo snapper delete 12-15` |
| En interface graphique | appli **Btrfs Assistant**, onglet Snapper |

- **Les tiens** (créés à la main) ne sont jamais effacés automatiquement. Garde-en peu : "système propre" (le 7), "logiciels et jeux installés", et "avant test ambiances" le temps des tests. Supprime ce dernier une fois le thème validé.
- **Les automatiques** de snap-pac (une paire avant/après chaque `pacman`, colonne Nettoyer = number) sont effacés tout seuls quand il y en a trop. Rien à faire.
- **Revenir à un snapshot** : redémarre, menu Limine > Snapshots > choisis-le. Le PC démarre dessus pour que tu vérifies. Si c'est le bon, Btrfs Assistant > Snapper > sélectionne-le > Restore, puis redémarre.

