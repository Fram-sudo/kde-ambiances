# Ambiances

**Français** · [English](README.en.md)

Un thème complet pour KDE Plasma 6 : 12 ambiances, chacune avec son fond d'écran animé, ses couleurs, ses polices et son curseur. Une barre du haut en pastilles, un dock, un centre de contrôle à tuiles, un lanceur et un presse-papiers. Tout change d'un coup quand tu passes d'une ambiance à l'autre.

![Tour des 12 ambiances](docs/media/tour-des-ambiances.webp)

[Vidéo en HD](docs/media/tour-des-ambiances.mp4)

> Les vidéos de cette page sont générées à partir du vrai code du thème. Les chiffres et les fichiers qu'on y voit sont des exemples.

## Installer

Il faut une distribution basée sur Arch (CachyOS, EndeavourOS, Manjaro…) avec **KDE Plasma 6 en session Wayland**. Ouvre un terminal et colle :

```
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/install.sh)"
```

Le script vérifie ta configuration avant de toucher à quoi que ce soit. Il demande ton mot de passe une fois, pour installer quelques paquets (Quickshell, cava, cliphist…). Le reste s'installe dans ton dossier personnel. Quand il a fini, déconnecte-toi puis reconnecte-toi.

Sur CachyOS, le terminal utilise fish : la commande ci-dessus marche telle quelle.

| Pour | Commande |
|---|---|
| Mettre à jour | `ambiance update` |
| Tout retirer | `ambiance uninstall` (Breeze et ta barre des tâches d'avant reviennent) |
| Voir la version | `ambiance version` |

## Les 12 ambiances

| | | |
|---|---|---|
| ![Sakura](docs/media/fonds/sakura.jpg) **Sakura** | ![Forêt](docs/media/fonds/foret.jpg) **Forêt** | ![Néon](docs/media/fonds/neon.jpg) **Néon** |
| ![Encre](docs/media/fonds/encre.jpg) **Encre** | ![Lo-fi](docs/media/fonds/lofi.jpg) **Lo-fi** | ![Golden hour](docs/media/fonds/golden.jpg) **Golden hour** |
| ![Course de rue](docs/media/fonds/course.jpg) **Course de rue** | ![Abysses](docs/media/fonds/abysses.jpg) **Abysses** | ![Aurore](docs/media/fonds/aurore.jpg) **Aurore** |
| ![Kiku](docs/media/fonds/kiku.jpg) **Kiku** | ![Hanabi](docs/media/fonds/hanabi.jpg) **Hanabi** | ![Chocolat](docs/media/fonds/chocolat.jpg) **Chocolat** |

Chaque ambiance change en même temps : couleurs de KDE et des applis, fond d'écran animé avec sa grande horloge, polices, curseur (avec son curseur d'attente), écran de chargement, écran de verrouillage et écran de connexion. Sakura, Encre, Golden hour, Kiku et Chocolat ont aussi une version sombre, avec le même fond d'écran.

Les fonds d'écran sont dessinés en direct, à 60 images par seconde. Chacun a sa vidéo : [Sakura](docs/media/fonds/sakura.mp4) · [Forêt](docs/media/fonds/foret.mp4) · [Néon](docs/media/fonds/neon.mp4) · [Encre](docs/media/fonds/encre.mp4) · [Lo-fi](docs/media/fonds/lofi.mp4) · [Golden hour](docs/media/fonds/golden.mp4) · [Course de rue](docs/media/fonds/course.mp4) · [Abysses](docs/media/fonds/abysses.mp4) · [Aurore](docs/media/fonds/aurore.mp4) · [Kiku](docs/media/fonds/kiku.mp4) · [Hanabi](docs/media/fonds/hanabi.mp4) · [Chocolat](docs/media/fonds/chocolat.mp4)

## Ce que ça donne

### L'accueil

![Accueil](docs/media/accueil.webp)

[Vidéo en HD](docs/media/accueil.mp4)

À l'ouverture de session, « Bonjour » (ou « Bonsoir » après 18 h) s'écrit lettre par lettre avec ton prénom, pendant que KDE charge. Le prénom vient de ton compte, personne n'a rien à régler. Ensuite le bureau apparaît en fondu, sur ton ambiance par défaut.

### Le bureau : pastilles et dock

![Bureau](docs/media/bureau.webp)

[Vidéo en HD](docs/media/bureau.mp4)

La barre des tâches de Plasma laisse la place à trois pastilles en haut et à un dock en bas. Tout reste caché tant que tu n'en as pas besoin :

- **En haut**, garde la souris un instant sur le bord : seule la pastille au-dessus descend.
  - À gauche : les bureaux virtuels. Un clic change de bureau, « + » en ajoute un, la molette passe au suivant, le clic droit renomme ou supprime.
  - Au centre : l'heure et le mode en cours. Un clic ouvre le centre de contrôle, le clic droit ouvre l'agenda.
  - À droite : musique, réseau, son, écran, notifications et applis de fond. Clic gauche pour un petit panneau, clic droit pour les réglages de KDE, molette sur le son pour le volume.
- **En bas**, le dock remonte quand la souris reste sur le bord. Les icônes grossissent sous le curseur. Un point sous une appli veut dire qu'elle est ouverte. Clic droit pour épingler ou retirer.

En jeu plein écran, rien ne descend tout seul.

### Le centre de contrôle (Meta+C)

Cinq pages de tuiles :

| Page | Tuiles par défaut |
|---|---|
| Accueil | profil, alimentation, mode d'énergie, raccourcis rapides (Wi-Fi, Bluetooth, nuit, ne pas déranger, micro, VPN, minuteur, téléphone), volume et luminosité, lecteur de musique, modes, météo, batteries des appareils, Pomodoro |
| Agenda | notifications, calendrier, prochains événements, tâches, horloges du monde |
| Audio | mixeur par appli, sortie son, micro |
| Système | jauges CPU, GPU, RAM, VRAM, graphiques, températures, ventilateurs, disques, processus, mises à jour, noyau, latence |
| Applis | Steam, OBS, GameMode, Discord, Firefox, captures d'écran |

Les **modes** (Normal, Jeu, Vidéo, Travail, Custom) règlent plusieurs choses d'un coup : ne pas déranger, dock caché, profil Performances, pas de mise en veille, lumière de nuit, Discord en silencieux… La roue dentée à côté permet de choisir ce que fait chacun. Tu peux garder plusieurs **dispositions** et passer de l'une à l'autre en un clic.

Les jauges affichent l'utilisation réelle en %, avec la température dessous. Les tailles sont en unités binaires (Gio), comme dans Dolphin et le Moniteur système de KDE.

### Changer d'ambiance

![Changer d'ambiance](docs/media/ambiance.webp)

[Vidéo en HD](docs/media/ambiance.mp4)

Les pastilles de couleur en haut du centre de contrôle changent d'ambiance. Un voile couvre l'écran, tout change dessous, puis le voile se lève. Le bouton soleil/lune passe à la version sombre quand elle existe. Au clavier : Meta+Maj+A pour l'ambiance suivante.

L'**ambiance par défaut** (Réglages > Général) revient à chaque ouverture de session, même si tu en as changé entre-temps.

### L'éditeur de tuiles

![Éditeur](docs/media/editeur.webp)

[Vidéo en HD](docs/media/editeur.mp4)

Le crayon passe en mode édition. Là seulement, tu peux déplacer une tuile en la tirant (les autres s'écartent), la redimensionner librement par son coin, la retirer avec la croix, ou en ajouter depuis le catalogue. Ctrl+Z annule. Si tu retires une tuile par erreur, un bandeau « Annuler » apparaît quelques secondes. Pareil pour une tâche supprimée ou une note vidée d'un coup.

### Les réglages

![Réglages](docs/media/reglages.webp)

[Vidéo en HD](docs/media/reglages.mp4)

La roue dentée ouvre les réglages. La barre de recherche trouve un réglage par son nom. Quelques-uns :

- **Photo de profil**, utilisée aussi par l'écran de verrouillage et la session KDE.
- **Ambiance par défaut** au démarrage.
- **Fond d'écran** : Animé (60 images/s), Économe (30 images/s, moins de calcul), Fixe (une image).
- **Animations** : Normales ou Réduites (quasi instantanées).
- **Police du système** : celle de l'ambiance, ou une autre comme Inter.
- **Heure du bureau** : un autre fuseau que celui de l'ordinateur, avec la ville affichée.
- **Ville de la météo**, format 24 h ou AM/PM, langue, intensité de la couleur d'accent.
- **Raccourcis** et **Détection** du matériel (écrans, manettes, applis installées).

### Le lanceur (Meta)

![Lanceur](docs/media/lanceur.webp)

[Vidéo en HD](docs/media/lanceur.mp4)

Meta seul (ou Meta+Espace, ou Alt+Espace) ouvre le lanceur. En haut, les applis épinglées et les plus utilisées. Taper cherche dans les applis, et un calcul comme `12*7` donne le résultat, copié avec Entrée. « Chercher partout » passe à la recherche de KDE (fichiers, réglages…).

### Le presse-papiers (Meta+V)

![Presse-papiers](docs/media/presse-papiers.webp)

[Vidéo en HD](docs/media/presse-papiers.mp4)

L'historique de ce que tu as copié, textes et images avec leur vignette. Les flèches et Entrée pour recoller, Suppr pour retirer une entrée, la recherche pour filtrer. « Tout effacer » vide l'historique : un premier clic arme le bouton, le deuxième confirme.

### Une sortie de session qui prévient

![Fermeture](docs/media/fermeture.webp)

[Vidéo en HD](docs/media/fermeture.mp4)

Avant d'éteindre, de redémarrer ou de fermer la session, le thème vérifie si quelque chose bloque : une mise à jour en cours, un document pas enregistré. Si oui, il te le dit avant de couper, avec de quoi aller sur la fenêtre concernée. Sinon, le voile de l'ambiance descend et c'est parti.

### L'aide-mémoire (Meta+/)

![Aide-mémoire](docs/media/aide.webp)

[Vidéo en HD](docs/media/aide.mp4)

Tous les raccourcis sur un seul écran. Sur un clavier AZERTY, Meta+F1 fait la même chose.

## Léger sur les ressources

- Le fond animé tourne dès que le bureau peut se voir. Il ne se met **en pause** que quand il est invisible : plein écran sur tous les écrans, ou écran verrouillé. Après une minute de pause, il libère même sa mémoire.
- Sur un portable **sur batterie**, il passe en Économe et revient à ton réglage sur secteur. Ça se désactive dans Réglages > Sur batterie.
- Les barres du son ne tournent que quand du son joue.
- `ambiance diag` montre ce que consomme chaque morceau du thème (CPU et RAM).

## Raccourcis

| Raccourci | Action |
|---|---|
| Meta | Lanceur et recherche (aussi Meta+Espace, Alt+Espace) |
| Meta+C | Centre de contrôle |
| Meta+V | Presse-papiers |
| Meta+/ ou Meta+F1 | Aide-mémoire des raccourcis |
| Meta+Maj+A | Ambiance suivante |
| Meta+J | Mode suivant (Normal, Jeu, Vidéo…) |
| Meta+L | Verrouiller |
| Meta+Ctrl+← / → | Bureau précédent / suivant |
| Meta+Ctrl+1 … 4 | Aller au bureau 1 à 4 |
| Impr. écran | Spectacle |
| Meta+Maj+S | Capture d'une zone |
| Meta+Impr. écran | Capture de la fenêtre |
| Maj+Impr. écran | Capture de tout l'écran |
| Meta+Maj+R | Enregistrement vidéo |
| Échap | Ferme ce qui est ouvert |
| Ctrl+Z | Annule dans l'éditeur de tuiles |

## La commande `ambiance`

| Commande | Effet |
|---|---|
| `ambiance set lofi` | Change d'ambiance (sakura, foret, neon, encre, lofi, golden, course, abysses, aurore, kiku, hanabi, chocolat) |
| `ambiance next` | Ambiance suivante |
| `ambiance default chocolat` | Ambiance au démarrage |
| `ambiance police Inter` | Police du système (`ambiance police` seul : celle de l'ambiance) |
| `ambiance diag` | CPU et RAM de chaque morceau du thème |
| `ambiance update` | Mise à jour |
| `ambiance uninstall` | Tout retirer |

## En cas de souci

| Problème | Solution |
|---|---|
| Le thème ne te plaît pas | `ambiance uninstall`, puis déconnexion |
| Bureau vide, plus de barre ni de dock | Alt+F2 ouvre la recherche de KDE, tape `konsole`, puis `ambiance uninstall` |
| Écran verrouillé qui refuse le mot de passe | Ctrl+Alt+F3, connecte-toi en texte, `loginctl unlock-sessions`, puis Ctrl+Alt+F1 (ou F2) |
| Session graphique cassée | Ctrl+Alt+F3, connecte-toi, `ambiance uninstall`, puis `sudo reboot` |

Pour signaler un problème, ouvre une issue avec la sortie de :

```
ambiance version
systemctl --user status ambiances-shell ambiances-bridge --no-pager | tail -20
journalctl --user -u ambiances-shell -n 30 --no-pager
```

## Crédits

Créé par **Framana** ([Fram-sudo](https://github.com/Fram-sudo)). Code sous licence MIT.

Construit avec [Quickshell](https://quickshell.org) pour la barre, le dock et le centre de contrôle. Les polices viennent de Google Fonts (licence OFL) et sont téléchargées à l'installation. La météo vient d'[Open-Meteo](https://open-meteo.com), sans compte.
