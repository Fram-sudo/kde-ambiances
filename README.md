# Ambiances

Un thème complet pour KDE Plasma 6 sur CachyOS (et les autres Arch) : 9 ambiances, une barre en trois pastilles, un dock qui grossit au survol, un centre de contrôle, des notifications, un écran de verrouillage et un écran de connexion. Tout change d'un clic, du curseur aux polices.

| Ambiance | Ambiance | Ambiance |
|---|---|---|
| Sakura (par défaut) | Forêt | Néon |
| Encre | Lo-fi | Golden hour |
| Course de rue | Abysses | Aurore |

## Installer

```bash
git clone https://github.com/Fram-sudo/kde-ambiances.git
cd kde-ambiances
./install.sh
```

L'installeur fabrique un vrai paquet Arch et l'installe avec pacman, dépendances comprises (Quickshell, cava...). Puis il lance `ambiance setup`, qui :

1. vérifie ta machine (Plasma 6, session Wayland) ;
2. enlève l'ancienne version `kde-ambiances` si elle est là ;
3. **prend une photo de ton bureau** (réglages KDE, panneaux, raccourcis, Konsole, GTK, Kvantum, démarrage auto) ;
4. met de côté ce qui entrerait en conflit : Kvantum, barres de titre Aurorae, autres docks ou barres (Latte, Plank, Waybar...) ;
5. retire les panneaux KDE et masque les icônes du bureau (tes fichiers ne bougent pas) ;
6. installe l'écran de verrouillage, les raccourcis, lance la coque ;
7. propose l'écran de connexion au même style (demande ton mot de passe) ;
8. applique l'ambiance par défaut.

Déconnecte-toi et reconnecte-toi une fois à la fin.

## Revenir en arrière

```bash
ambiance restore            # remet le bureau de la toute première photo
sudo pacman -R ambiances    # enlève le paquet
```

`ambiance snapshots` liste les photos, `ambiance restore <nom>` en remet une précise.

## Au quotidien

| Commande ou raccourci | Effet |
|---|---|
| Meta+C | Centre de contrôle |
| Meta+Shift+A | Ambiance suivante |
| `ambiance set neon` | Change d'ambiance |
| `ambiance default foret` | Ambiance par défaut (et de l'écran de connexion) |
| `ambiance doctor` | Vérifie chaque pièce et affiche les erreurs |
| `ambiance shell restart` | Relance la barre et le dock |

## Comment c'est fait

| Pièce | Rôle |
|---|---|
| Coque (Quickshell) | La barre, le dock, le centre de contrôle et les notifications. Elle dessine sur la couche « superposée » de Wayland : toujours au-dessus des fenêtres, plein écran compris, sauf pendant un jeu. |
| `ambiance-bridge` | KWin ne donne pas la liste des fenêtres aux autres programmes. Ce service charge un petit script dans KWin qui la lui envoie, et la transmet à la coque. Il surveille aussi GameMode et le verrouillage. |
| Plasma | Garde le fond d'écran animé, la recherche (KRunner), le volume à l'écran et l'écran de verrouillage. |
| `ambiance-audio` | Analyse le son avec cava, pour le halo du fond et le visualiseur. Seulement quand de la musique joue. |

Aucune commande n'est lancée en boucle : la coque lit PipeWire, MPRIS, les applis de fond et les notifications en direct.

## Les fichiers

```
bin/ambiance            mise en place, restauration, changement d'ambiance, diagnostic
bin/ambiance-helper     petites commandes du centre de contrôle (processus, réseau, Steam...)
bin/ambiance-mode       modes Jeu, Vidéo, Travail, Custom
bin/ambiance-detect     détection du matériel (écrans, capteurs, périphériques)
bin/ambiance-audio      cava -> fond d'écran et coque
bridge/                 ambiance-bridge et le script KWin
shell/                  la coque Quickshell
  bar/                  les trois pastilles du haut, le menu des applis de fond
  dock/                 le dock et son menu
  cc/                   le centre de contrôle (pages, tuiles, réglages)
  notifs/               les bulles de notification
  Theme.qml ...         ambiance active, réglages, son, musique, notifications, lien avec KWin
plasma/wallpaper        fond d'écran animé (motifs, horloge, halo)
plasma/lockscreen       écran de verrouillage (kscreenlocker)
sddm/ambiances          écran de connexion (le même, branché sur SDDM)
data/ambiances.json     les 9 ambiances : couleurs, arrondis, polices, motifs
tools/build.py          génère couleurs KDE, styles Plasma, curseurs, Konsole dans build/
systemd/                services de session
PKGBUILD, install.sh    le paquet et son installeur
```

## Limites connues

- Il faut une session Wayland.
- Les icônes des applis viennent de ton thème d'icônes ; elles sont posées dans des carrés aux couleurs de l'ambiance.
- Les copies de fichiers de Dolphin n'ont plus leur barre de progression dans les notifications (elle reste dans Dolphin).

## Licence

MIT. Polices : SIL Open Font License (Google Fonts). Développé par Framana.
