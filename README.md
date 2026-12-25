<div align="center">

# Ambiances

**12 ambiances pour KDE Plasma 6. Fonds animés, couleurs, polices, dock et centre de contrôle : tout change d'un coup.**

[![KDE Plasma 6](https://img.shields.io/badge/KDE_Plasma-6-1d99f3?logo=kde&logoColor=white)](https://kde.org/plasma-desktop/)
[![Wayland](https://img.shields.io/badge/Wayland-oui-ffbc00)](#installer)
[![Arch · CachyOS](https://img.shields.io/badge/Arch_·_CachyOS-compatible-1793d1?logo=archlinux&logoColor=white)](#installer)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-green)](LICENSE)

**Français** · [English](README.en.md)

![Les 12 ambiances](docs/media/tour-des-ambiances.webp)

### [▶ Essayer la démo en direct](https://fram-sudo.github.io/kde-ambiances/demo/) &nbsp;·&nbsp; [⬇ Installer](#installer)

</div>

La démo tourne dans ton navigateur, avec les vrais fonds animés. Change d'ambiance, ouvre le centre de contrôle, fais monter le dock : tu vois à quoi t'attendre avant d'installer quoi que ce soit.

## Les 12 ambiances

<table>
<tr>
<td align="center"><img src="docs/media/fonds/sakura.webp" width="100%"><br><b>Sakura</b></td>
<td align="center"><img src="docs/media/fonds/foret.webp" width="100%"><br><b>Forêt</b></td>
<td align="center"><img src="docs/media/fonds/neon.webp" width="100%"><br><b>Néon</b></td>
</tr>
<tr>
<td align="center"><img src="docs/media/fonds/encre.webp" width="100%"><br><b>Encre</b></td>
<td align="center"><img src="docs/media/fonds/lofi.webp" width="100%"><br><b>Lo-fi</b></td>
<td align="center"><img src="docs/media/fonds/golden.webp" width="100%"><br><b>Golden hour</b></td>
</tr>
<tr>
<td align="center"><img src="docs/media/fonds/course.webp" width="100%"><br><b>Course de rue</b></td>
<td align="center"><img src="docs/media/fonds/abysses.webp" width="100%"><br><b>Abysses</b></td>
<td align="center"><img src="docs/media/fonds/aurore.webp" width="100%"><br><b>Aurore</b></td>
</tr>
<tr>
<td align="center"><img src="docs/media/fonds/kiku.webp" width="100%"><br><b>Kiku</b></td>
<td align="center"><img src="docs/media/fonds/hanabi.webp" width="100%"><br><b>Hanabi</b></td>
<td align="center"><img src="docs/media/fonds/chocolat.webp" width="100%"><br><b>Chocolat</b></td>
</tr>
</table>

Chaque ambiance change tout en même temps : couleurs de KDE et des applis, fond animé à 60 images par seconde avec sa grande horloge, polices, curseur, écrans de chargement, de verrouillage et de connexion. Sakura, Encre, Golden hour, Kiku et Chocolat ont aussi une version sombre.

## Ce que ça change

<table>
<tr>
<td width="50%" valign="top">

### Un bureau épuré
![Bureau](docs/media/bureau.webp)
Trois pastilles en haut, un dock en bas. Tout reste caché et descend quand la souris s'approche du bord. Le dock montre combien de fenêtres chaque appli a ouvertes.

</td>
<td width="50%" valign="top">

### Changer d'ambiance
![Changer d'ambiance](docs/media/ambiance.webp)
Un clic sur une pastille de couleur : un voile couvre l'écran, tout change dessous, le voile se lève. Ou Meta+Maj+A pour la suivante.

</td>
</tr>
<tr>
<td valign="top">

### Le centre de contrôle (Meta+C)
![Éditeur de tuiles](docs/media/editeur.webp)
Des pages de tuiles : musique, son, Wi-Fi, météo, agenda, jauges du PC, Steam, OBS… Tu les déplaces et les redimensionnes comme tu veux en mode édition.

</td>
<td valign="top">

### Des réglages simples
![Réglages](docs/media/reglages.webp)
Ambiance au démarrage, fond Animé, Économe ou Fixe, animations réduites, police du système, fuseau de l'horloge… Avec une recherche.

</td>
</tr>
<tr>
<td valign="top">

### Le lanceur (Meta)
![Lanceur](docs/media/lanceur.webp)
Tes applis, la recherche, et même les calculs (`12*7`, puis Entrée pour copier le résultat).

</td>
<td valign="top">

### Le presse-papiers (Meta+V)
![Presse-papiers](docs/media/presse-papiers.webp)
Tout ce que tu as copié : textes, liens, images, couleurs. Avec une recherche, un aperçu, et des épinglés qui restent.

</td>
</tr>
<tr>
<td valign="top">

### Un accueil à ton nom
![Accueil](docs/media/accueil.webp)
« Bonjour » ou « Bonsoir » avec ton prénom pendant le chargement de KDE, puis le bureau en fondu.

</td>
<td valign="top">

### Une sortie qui prévient
![Fermeture](docs/media/fermeture.webp)
Avant d'éteindre, le thème vérifie qu'aucune mise à jour ne tourne et qu'aucun document n'est resté sans être enregistré.

</td>
</tr>
</table>

> Les images, les vidéos et la démo montrent encore l'interface de la version 3. Celles de la 4 arrivent.

Et aussi : notifications avec l'icône de l'appli, aide-mémoire des raccourcis (Meta+/), modes Jeu, Vidéo et Travail (Meta+J), effet sur le bureau qui suit la musique (vagues, barres ou couronne), captures à annoter, écran Quitter, fond en pause tout seul quand il ne se voit pas.

## Installer

Il faut une distribution basée sur Arch (CachyOS, EndeavourOS, Manjaro…) avec **KDE Plasma 6 en session Wayland**. Ouvre un terminal et colle :

```
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/install.sh)"
```

Le script vérifie ta configuration avant de toucher à quoi que ce soit, demande ton mot de passe une fois pour quelques paquets, puis installe le reste dans ton dossier personnel. Déconnecte-toi et reconnecte-toi : c'est prêt.

| Pour | Commande |
|---|---|
| Mettre à jour | `ambiance update` |
| Tout retirer | `ambiance uninstall` (Breeze et ta barre d'avant reviennent) |
| Voir la version | `ambiance version` |

## En détail

<details>
<summary><b>Le bureau : pastilles et dock</b></summary>

- **En haut**, garde la souris un instant sur le bord : seule la pastille au-dessus descend.
  - À gauche : les bureaux virtuels. Clic pour changer, « + » pour en ajouter, molette pour passer au suivant, clic droit pour renommer ou supprimer.
  - Au centre : l'heure et le mode en cours. Clic : le centre de contrôle. Clic droit : l'agenda.
  - À droite : musique, réseau, son, écran, notifications et applis de fond.
- **En bas**, le dock monte quand la souris reste sur le bord. Les icônes grossissent sous le curseur. Un point sous une appli ouverte, une bulle avec le nombre de fenêtres à partir de 2. Avec plusieurs fenêtres, un clic montre la liste, la molette passe de l'une à l'autre. Clic droit pour épingler ou retirer.
- En jeu plein écran, rien ne descend tout seul.

</details>

<details>
<summary><b>Le centre de contrôle</b></summary>

Les pages de départ, à arranger comme tu veux :

| Page | Tuiles |
|---|---|
| Accueil | profil, alimentation, mode d'énergie, raccourcis rapides, volume et luminosité, musique, modes, météo, batteries des appareils, Pomodoro |
| Agenda | notifications, calendrier, prochains événements, tâches, horloges du monde |
| Audio | mixeur par appli, sortie son, micro |
| Système | jauges CPU, GPU, RAM, VRAM, graphiques, températures, ventilateurs, disques, processus, mises à jour |
| Applis | Steam, OBS, GameMode, Discord, Firefox, captures d'écran |

Le crayon passe en mode édition : déplacer, redimensionner, retirer, ajouter depuis le catalogue. Ctrl+Z annule, et un bandeau « Annuler » apparaît après chaque suppression. Les **modes** (Normal, Jeu, Vidéo, Travail, Custom) règlent plusieurs choses d'un coup : ne pas déranger, dock caché, profil Performances, pas de mise en veille, lumière de nuit…

</details>

<details>
<summary><b>Léger sur les ressources</b></summary>

- Le fond animé tourne dès que le bureau peut se voir, et se met en pause quand il est invisible (plein écran, écran verrouillé). Après une minute de pause, il libère sa mémoire.
- Sur un portable sur batterie, il passe en Économe (réglable).
- L'effet sonore ne tourne que quand du son joue.
- `ambiance diag` montre ce que consomme chaque morceau du thème.

</details>

<details>
<summary><b>Raccourcis</b></summary>

| Raccourci | Action |
|---|---|
| Meta | Lanceur et recherche (aussi Meta+Espace, Alt+Espace) |
| Meta+C | Centre de contrôle |
| Meta+V | Presse-papiers |
| Meta+/ ou Meta+F1 | Aide-mémoire des raccourcis |
| Meta+Maj+A | Ambiance suivante |
| Meta+J | Mode suivant (Normal, Jeu, Vidéo…) |
| Meta+L | Verrouiller |
| Ctrl+Alt+Suppr | Quitter : veille, session, redémarrer, éteindre |
| Meta+Ctrl+← / → | Bureau précédent / suivant |
| Impr. écran, Meta+Maj+S | Captures d'écran |
| Meta+Maj+R | Enregistrement vidéo |
| Échap | Ferme ce qui est ouvert |

</details>

<details>
<summary><b>La commande <code>ambiance</code></b></summary>

| Commande | Effet |
|---|---|
| `ambiance set lofi` | Change d'ambiance (sakura, foret, neon, encre, lofi, golden, course, abysses, aurore, kiku, hanabi, chocolat) |
| `ambiance next` | Ambiance suivante |
| `ambiance default chocolat` | Ambiance au démarrage |
| `ambiance police Inter` | Police du système (`ambiance police` seul : celle de l'ambiance) |
| `ambiance verrou essai` / `activer` / `desactiver` | Écran verrouillé des ambiances : l'essayer dans une fenêtre, l'activer, remettre celui de KDE |
| `ambiance diag` | CPU et RAM de chaque morceau du thème |
| `ambiance update` / `dossier` / `uninstall` / `version` | Mise à jour, emplacement du dépôt sur ton PC, désinstallation, version |

</details>

<details>
<summary><b>En cas de souci</b></summary>

| Problème | Solution |
|---|---|
| Le thème ne te plaît pas | `ambiance uninstall`, puis déconnexion |
| Bureau vide, plus de barre ni de dock | Alt+F2, tape `konsole`, puis `ambiance uninstall` |
| Écran verrouillé qui refuse le mot de passe | Ctrl+Alt+F3, connecte-toi, `loginctl unlock-sessions`, puis Ctrl+Alt+F1 (ou F2) |
| Session graphique cassée | Ctrl+Alt+F3, connecte-toi, `ambiance uninstall`, puis `sudo reboot` |

Pour signaler un problème, ouvre une issue avec la sortie de `ambiance version` et de `journalctl --user -u ambiances-shell -n 30 --no-pager`.

</details>

<details>
<summary><b>Vidéos en haute définition</b></summary>

[Bureau](docs/media/bureau.mp4) · [Changer d'ambiance](docs/media/ambiance.mp4) · [Éditeur](docs/media/editeur.mp4) · [Réglages](docs/media/reglages.mp4) · [Lanceur](docs/media/lanceur.mp4) · [Presse-papiers](docs/media/presse-papiers.mp4) · [Accueil](docs/media/accueil.mp4) · [Fermeture](docs/media/fermeture.mp4) · [Aide-mémoire](docs/media/aide.mp4) · [Tour des ambiances](docs/media/tour-des-ambiances.mp4)

Chaque fond animé : [Sakura](docs/media/fonds/sakura.mp4) · [Forêt](docs/media/fonds/foret.mp4) · [Néon](docs/media/fonds/neon.mp4) · [Encre](docs/media/fonds/encre.mp4) · [Lo-fi](docs/media/fonds/lofi.mp4) · [Golden hour](docs/media/fonds/golden.mp4) · [Course de rue](docs/media/fonds/course.mp4) · [Abysses](docs/media/fonds/abysses.mp4) · [Aurore](docs/media/fonds/aurore.mp4) · [Kiku](docs/media/fonds/kiku.mp4) · [Hanabi](docs/media/fonds/hanabi.mp4) · [Chocolat](docs/media/fonds/chocolat.mp4)

</details>

## Crédits

Créé par **Framana** ([Fram-sudo](https://github.com/Fram-sudo)). Code sous licence MIT. Construit avec [Quickshell](https://quickshell.org). Polices Google Fonts (licence OFL), téléchargées à l'installation. Météo [Open-Meteo](https://open-meteo.com), sans compte. Icônes d'applis de la démo : [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) (GPL-3.0).
