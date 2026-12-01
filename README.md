# kde-ambiances

Un rice complet pour **KDE Plasma 6**, pensé pour **CachyOS** (et toute distribution Arch). Neuf ambiances qu'on change en un clic, un centre de contrôle à tuiles, un écran de verrouillage animé, des curseurs assortis et des modes (Jeu, Vidéo, Travail) qui s'activent tout seuls.

Développé par **Framana**.

![Les 9 ambiances](docs/ambiances.png)

## Ce qu'il y a dedans

| Élément | Ce que ça fait |
|---|---|
| 9 ambiances | Sakura, Forêt, Néon, Encre, Lo-fi, Golden hour, Course de rue, Abysses, Aurore. Chacune change les couleurs de KDE, le style Plasma, les curseurs, Konsole, le fond d'écran animé et l'écran de verrouillage. |
| Fond d'écran animé | Le motif de l'ambiance (pétales, lucioles, pluie, bulles, aurore...), l'heure, la date et un halo dont les barres suivent le son en direct. |
| Barre du haut | Trois pastilles qui flottent, chacune dans son propre panneau : bureaux virtuels, heure (ouvre le centre de contrôle), musique, Wi-Fi, son, langue, recherche et notifications. Elles restent toujours affichées, les fenêtres passent dessous et gardent tout l'écran, et la souris passe entre elles. |
| Dock | Les vraies icônes des applis dans des carrés aux couleurs de l'ambiance, qui grossissent au survol comme sur macOS. Il se cache quand une fenêtre le recouvre. |
| Centre de contrôle | Un widget dans la barre : l'heure, et au clic une grille de tuiles sur 5 pages (Accueil, Agenda, Audio, Système, Applis). Tuiles déplaçables et redimensionnables, catalogue de 50 tuiles, dispositions liées aux modes, clic droit partout. |
| Écran de verrouillage | Anneaux animés, cadenas qui s'ouvre, « Bonjour » lettre par lettre. Trois essais ratés, 30 s d'attente. |
| Curseurs | La flèche, la main, le texte et deux curseurs d'attente animés, à la couleur de chaque ambiance. |
| Modes | Normal, Jeu, Vidéo, Travail, Custom. Ne pas déranger, dock masqué, profil Performance, lumière douce... Jeu se lance avec GameMode, Vidéo avec un plein écran, Travail en semaine de 9 h à 18 h. |
| Détection | Au premier lancement, la machine est analysée (processeur, carte graphique, écrans, batterie, capteurs, applis). Les tuiles s'adaptent toutes seules. Un ami peut l'installer sur un portable Intel sans Steam, ça marche aussi. |

![Centre de contrôle](docs/centre-de-controle.png)

## Installation

Il faut KDE Plasma 6. Ouvre un terminal (si tu es sous fish, ça marche tel quel) :

```bash
git clone https://github.com/Fram-sudo/kde-ambiances.git
cd kde-ambiances
./install.sh --propre
```

`--propre` est l'option conseillée. L'installeur sauvegarde d'abord tes réglages KDE et le contenu de ton Bureau dans `~/.local/share/kde-ambiances-sauvegardes/`, remet les panneaux et les widgets de Plasma à zéro, puis installe tout avec la disposition de la maquette : trois pastilles en haut, le dock en bas. Rien n'est supprimé, tout est mis de côté.

Autres façons :

| Commande | Ce que ça fait |
|---|---|
| `./install.sh --panels` | Garde tes réglages, remplace seulement tes panneaux (sauvegardés avant) |
| `./install.sh` | Ne touche pas à tes panneaux : tu ajoutes les widgets « Centre de contrôle Ambiances » et « Dock Ambiances » toi-même |
| `./install.sh --no-deps` | N'installe aucun paquet |

À la fin, déconnecte-toi et reconnecte-toi une fois (curseurs, raccourcis, effets KWin).

Un souci ? Lance `ambiance-doctor` : il vérifie chaque morceau et affiche les erreurs des widgets.

### Ce que l'installeur fait

1. Il installe les paquets utiles avec pacman : `python ddcutil power-profiles-daemon pacman-contrib wl-clipboard upower libnotify qt6-websockets cava`. Il charge le module `i2c-dev` pour régler la luminosité de l'écran en DDC/CI. Sur une carte mère MSI, il propose le pilote `nct6687d-dkms-git` (AUR) pour lire les ventilateurs.
2. Il copie les scripts dans `~/.local/bin`.
3. Il télécharge les polices (Google Fonts, licence OFL) dans `~/.local/share/fonts/kde-ambiances`.
4. Il installe les thèmes, le fond d'écran, le widget, l'écran de verrouillage et les deux effets KWin.
5. Il met en place les modes automatiques (GameMode, minuteurs systemd), le service audio et les raccourcis.
6. Il lance la détection, puis applique l'ambiance par défaut (Sakura).

Rien n'est installé en root à part les paquets. Tout le reste est dans ton dossier personnel.

### Optionnel

| Paquet | Pour quoi |
|---|---|
| `gamemode` | Le mode Jeu automatique et la tuile GameMode |
| `obs-cmd` (AUR) | La tuile OBS. Dans OBS : Outils > Paramètres du serveur WebSocket > activer. Si tu mets un mot de passe, configure obs-cmd avec. |
| `kdeconnect` | La tuile Téléphone |
| `mangohud` | La tuile MangoHud |
| `solaar` | Les batteries Logitech les plus anciennes (les récentes passent déjà par UPower) |

## Utilisation

### Changer d'ambiance

Clique sur une pastille en haut du centre de contrôle. Ou dans un terminal :

```bash
ambiance list           # les 9 ambiances
ambiance set neon       # applique Néon
ambiance next           # la suivante (aussi Meta+Maj+A)
ambiance default foret  # l'ambiance par défaut
```

### Les modes

Clique sur un mode dans la tuile Modes, ou `ambiance-mode jeu`, `ambiance-mode normal`... `Meta+J` passe au mode suivant. Les effets de chaque mode et les déclenchements automatiques se règlent dans Réglages > Modes du centre de contrôle.

### Raccourcis

| Raccourci | Action |
|---|---|
| `Meta+C` | Ouvrir ou fermer le centre de contrôle |
| `Meta+Espace` | Recherche (KRunner) |
| `Meta+L` | Verrouiller |
| `Meta+J` | Mode suivant |
| `Meta+Maj+A` | Ambiance suivante |

Pour les changer : Paramètres système > Raccourcis clavier. Le déverrouillage n'a pas de raccourci, il demande toujours ton mot de passe (ou une empreinte, ou une YubiKey si tu les as configurées dans PAM).

### Agenda Google

Dans Google Agenda sur le web : Paramètres > ton agenda > « Adresse secrète au format iCal ». Copie-la et colle-la dans Réglages > Général > Agenda Google. Elle est gardée dans `~/.config/kde-ambiances/agenda.url`, lisible par toi seul.

### Écran de verrouillage

Pour le tester sans rien risquer :

```bash
/usr/lib/kscreenlocker_greet --testing
```

Si jamais l'écran de verrouillage plantait, KDE affiche un message et on déverrouille avec `loginctl unlock-session` depuis un autre terminal (Ctrl+Alt+F3). Attention aussi : Arch bloque le compte 10 minutes après 3 mauvais mots de passe (`/etc/security/faillock.conf`). C'est indépendant de l'attente de 30 s de l'écran.

![Écran de verrouillage](docs/verrouillage.png)

## Quel fichier correspond à quoi

```
kde-ambiances/
├── install.sh / uninstall.sh        installer et désinstaller
├── ambiances/ambiances.json         LA source des 9 ambiances (couleurs, polices, motif)
├── tools/build.py                   régénère les thèmes depuis ambiances.json
├── bin/
│   ├── ambiance                     change d'ambiance (couleurs, style, curseurs, Konsole, fond, verrouillage)
│   ├── ambiance-mode                active un mode et ses effets
│   ├── ambiance-detect              analyse le matériel → ~/.config/kde-ambiances/hardware.json
│   ├── ambiance-helper              petites commandes JSON utilisées par le centre de contrôle
│   ├── ambiance-audio               analyse le son (cava) et l'envoie au halo et au visualiseur
│   └── ambiance-doctor              vérifie l'installation
├── themes/                          généré par build.py
│   ├── color-schemes/               schémas de couleurs KDE
│   ├── desktoptheme/                styles Plasma : fenêtres du centre de contrôle, infobulles, barres transparentes
│   ├── cursors/                     curseurs Xcursor (24 à 64 px, attente animée)
│   └── konsole/                     couleurs du terminal
├── shared/                          fond animé (Backdrop, Motif, SoftBlob), son en direct (AudioLevels), jetons des ambiances
├── wallpaper/                       paquet du fond d'écran animé
├── plasmoid/
│   ├── com.framana.desktops/        pastille de gauche de la barre (bureaux virtuels)
│   ├── com.framana.status/          pastille de droite de la barre
│   ├── com.framana.dock/            le dock (Dock.qml : grossissement, DockMenu.qml : clic droit)
│   └── com.framana.controlcentre/contents/ui/
│       ├── main.qml                 le widget : la pastille de l'heure + le centre de contrôle en popup
│       ├── DesktopsPill.qml         pastille de gauche (copiée dans com.framana.desktops)
│       ├── StatusPill.qml           pastille de droite (copiée dans com.framana.status)
│       ├── ControlCentre.qml        en-tête, grille, menus, infobulles
│       ├── Tiles.js                 catalogue : tailles autorisées, noms, conditions matérielles
│       ├── Settings.qml             réglages (général, dispositions, raccourcis, modes, détection)
│       ├── SensorsHub.qml           capteurs KDE (CPU, GPU, RAM, réseau, disques)
│       ├── tiles/                   une tuile = un fichier
│       └── components/              boutons, curseurs, interrupteurs, jauges, icônes
├── lockscreen/                      écran de verrouillage (paquet look-and-feel, partie lockscreen seulement)
├── kwin/
│   ├── ambiances-video/             script : mode Vidéo quand une vidéo est en plein écran
│   └── ambiances-entree/            effet : la barre et le dock arrivent au déverrouillage
├── systemd/                         unités utilisateur des modes automatiques
├── layout/panels.js                 disposition de la maquette (avec --propre ou --panels)
└── tools/tray.py                    allège la zone de notification (icônes des applis seulement)
```

Tes réglages à toi sont dans `~/.config/kde-ambiances/` : `current` (ambiance), `mode`, `modes.json`, `hardware.json`, `agenda.url`. Les dispositions de tuiles, tâches et notes sont dans la config du widget.

## D'où viennent les données

Rien ne part sur Internet à part la météo (Open-Meteo, sans compte), ton agenda (l'adresse que tu donnes) et ton flux RSS.

| Tuile | Source |
|---|---|
| Lecteur | MPRIS (Spotify, Firefox et Chromium avec Deezer ou YouTube, VLC, mpv...) |
| Visualiseur, halo, petites barres de la barre du haut | `cava` sur PipeWire, via le service `ambiance-audio` (rien ne sort de ta machine) |
| Volume par appli, sorties, micro | PipeWire (`pactl`, `wpctl`) et le module son de Plasma pour le vu-mètre du micro |
| Jauges, graphiques | ksystemstats (capteurs KDE), compatible AMD, NVIDIA et Intel |
| Températures, ventilateurs | hwmon (`/sys/class/hwmon`), tout ce que le noyau expose |
| Batteries | UPower |
| Wi-Fi, VPN | NetworkManager (`nmcli`) |
| Bluetooth | `bluetoothctl` |
| Notifications | l'historique des notifications de Plasma |
| Écran | `ddcutil` (DDC/CI) ou le rétroéclairage du portable |
| Steam | tes fichiers Steam locaux (jeux installés, dernière partie, jaquettes) |

## Modifier une ambiance

Change les couleurs dans `ambiances/ambiances.json`, puis :

```bash
python3 tools/build.py   # il faut python-pillow et librsvg pour les curseurs
./install.sh --no-deps
```

## Limites connues

- Le changement FR/EN est immédiat dans le centre de contrôle et sur l'écran de verrouillage. Les applis KDE gardent la langue du système.
- Les événements récurrents de l'agenda ne sont pas encore développés : seule la première occurrence apparaît.
- Les icônes de fond des applis (Discord, Steam...) s'affichent à droite de la pastille, sans fond. Une petite flèche donne accès à l'historique des notifications de KDE.
- On ne peut pas encore réordonner le dock en glissant les icônes.
- Une fenêtre agrandie passe sous les pastilles du haut, ses boutons fermer/agrandir/réduire aussi. Pour la fermer : Alt+F4, ou fais-la glisser vers le bas par sa barre de titre entre deux pastilles.
- La détection du mode Vidéo voit aussi un navigateur passé en plein écran avec F11.

## Désinstaller et revenir en arrière

```bash
./uninstall.sh                  # remet Breeze, enlève tout
./uninstall.sh --restaurer      # et remet tout comme avant "install.sh --propre" (réglages, panneaux, Bureau)
./uninstall.sh --restore-panels # et remet tes panneaux d'avant "install.sh --panels"
```

Déconnecte-toi et reconnecte-toi ensuite.

## Licence

MIT. Les polices téléchargées sont sous licence SIL Open Font License (Google Fonts).
