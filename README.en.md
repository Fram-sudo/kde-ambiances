<div align="center">

<h1><img src="docs/media/affiche.webp" width="100%" alt="Ambiances"></h1>

### A KDE Plasma 6 desktop that changes mood whenever you like.<br>12 living worlds, one click to go from one to the next.

<a href="https://fram-sudo.github.io/kde-ambiances/docs/media/ambiances.mp4"><img src="docs/media/bouton-video-en.png" alt="Watch the 2-minute video" height="50"></a>&nbsp;&nbsp;<a href="https://fram-sudo.github.io/kde-ambiances/demo/?lang=en"><img src="docs/media/bouton-demo-en.png" alt="Try the demo in your browser" height="50"></a>&nbsp;&nbsp;<a href="#install"><img src="docs/media/bouton-installer-en.png" alt="Install" height="50"></a>

[Français](README.md) &nbsp;|&nbsp; **English**

</div>

<br>

The demo runs in your browser, nothing to install. Go play with it, it's the easiest way to see if you like it.

<br>

## Pick your world

Petals fall, the turtle swims by, cars rush past under the street lights. Everything moves, at 60 frames per second, and everything pauses while you play.

And it's more than the wallpaper: KDE and app colours, the font, the cursor, the lock screen and the login screen all follow. Sakura, Encre, Golden hour, Kiku and Chocolat also have a dark version.

<div align="center">

<img src="docs/media/fonds/sakura.webp" width="33%" alt="Sakura"><img src="docs/media/fonds/foret.webp" width="33%" alt="Forêt"><img src="docs/media/fonds/neon.webp" width="33%" alt="Néon"><br>
<img src="docs/media/fonds/encre.webp" width="33%" alt="Encre"><img src="docs/media/fonds/lofi.webp" width="33%" alt="Lo-fi"><img src="docs/media/fonds/golden.webp" width="33%" alt="Golden hour"><br>
<img src="docs/media/fonds/course.webp" width="33%" alt="Course de rue"><img src="docs/media/fonds/abysses.webp" width="33%" alt="Abysses"><img src="docs/media/fonds/aurore.webp" width="33%" alt="Aurore"><br>
<img src="docs/media/fonds/kiku.webp" width="33%" alt="Kiku"><img src="docs/media/fonds/hanabi.webp" width="33%" alt="Hanabi"><img src="docs/media/fonds/chocolat.webp" width="33%" alt="Chocolat"><br>

</div>

<br>

## Everything in one place

<kbd>Meta</kbd> + <kbd>C</kbd> and the control centre opens. Music, Wi-Fi, per-app volume, agenda, temperatures, Steam games, OBS: there are 62 tiles. Take the ones you need, put them where you want, at the size you want.

<img src="docs/media/centre.webp" width="100%" alt="The control centre and its five pages">

<br>

## The little things

<img src="docs/media/ciel.webp" align="right" width="462" alt="What's the weather like?">

### What's the weather like?

Leave the mouse on the time. Your city's sky opens inside the pill, with the real weather and the real time. If it's raining outside, it's raining inside. The weather tile turns it into a landscape: slide the mouse over it and the hours go by.

<br clear="all">

<img src="docs/media/pastille.webp" align="left" width="462" alt="One pill for everything">

### One pill for everything

A message, the volume, a new track, a timer: the middle pill grows, shows you, then closes. The rest of the time, it hides.

<br clear="all">

<img src="docs/media/journee.webp" align="right" width="462" alt="Sakura in the morning, Lo-fi at night">

### Sakura in the morning, Lo-fi at night

Give each part of the day its own ambiance. The desktop changes by itself, following your city's sun or your own hours.

<br clear="all">

<img src="docs/media/recherche.webp" align="left" width="462" alt="Type it, found it">

### Type it, found it

<kbd>Meta</kbd> opens the launcher. It finds your apps, your files and your open windows, and remembers what you pick. It takes requests too: `timer 10 min`, `volume 30`, `25 km to miles`, `time in Tokyo`, `shut down in 30 min`, `yt lofi`, `:fire`.

<br clear="all">

<img src="docs/media/presse-papiers.webp" align="right" width="462" alt="Everything you copied">

### Everything you copied

<kbd>Meta</kbd>+<kbd>V</kbd>. Your copies as cards: you see the picture, the colour, the code right away. Name what you pin, copy several texts at once, edit before copying. A password flagged by its app stays hidden and is gone after 8 minutes.

<br clear="all">

<img src="docs/media/dock.webp" align="left" width="462" alt="A dock that reacts">

### A dock that reacts

Icons grow under the mouse. A dot for open apps, a bubble to count their windows. It comes up when you touch the bottom of the screen.

<br clear="all">

<img src="docs/media/ramadan.webp" align="right" width="462" alt="Prayers and Ramadan">

### Prayers and Ramadan

Turn them on and the pill reminds you of the five prayers for your city. The tile also shows how long you have left for Fajr. During Ramadan, it counts the minutes to iftar.

<br clear="all">

<img src="docs/media/consommation.webp" align="left" width="462" alt="Light on a laptop">

### Light on a laptop

On a laptop, the living wallpaper slows down a little and rests when you're away. The dock and the panel stay just as fast. Pick it in Settings > Power use, with a button to measure it.

<br clear="all">

There are also screenshots you can annotate, a lock screen with your music, desktop colours that move with sound, and a shortcut cheat sheet with <kbd>Meta</kbd> + <kbd>/</kbd>.

<details>
<summary><b>See the rest in pictures</b></summary>
<br>

<div align="center">

<img src="docs/media/sombre.webp" width="49%" alt="Going dark" title="Going dark">
<img src="docs/media/modes.webp" width="49%" alt="Game, Video and Work modes" title="Game, Video and Work modes">
<img src="docs/media/bureaux.webp" width="49%" alt="Moving between desktops" title="Moving between desktops">

</div>

</details>

<br>

## Install

You need KDE Plasma 6 in a Wayland session. Each system has its own command: pick yours and paste it in a terminal. If you pick the wrong one, it stops without touching anything.

### Arch and derivatives

CachyOS, EndeavourOS, Manjaro, Arch…

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/systemes/arch/install.sh)"
```

### TUXEDO OS

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/systemes/tuxedo/install.sh)"
```

Here the script also builds Quickshell, the engine behind the dock, which isn't in TUXEDO's repositories. Allow 2 to 10 extra minutes the first time. Other Ubuntu or Debian-based systems aren't supported.

### Then

The script checks your setup before touching anything, then asks for your password to install a few packages. Log out, log back in, and that's it. The theme and its commands are the same everywhere.

**Not your thing?** Type `ambiance uninstall`. Your previous taskbar and login screen come back.

**A new version is out?** The pill tells you, and nothing installs without your click. If an update doesn't suit you, put the previous version back in Settings > Updates.

<br>

## Going further

<details>
<summary><b>Choose the install folder</b></summary>
<br>

**Want to pick the folder?** Clone the repo wherever you like and install from there. `ambiance update` will follow that folder.
```
git clone https://github.com/Fram-sudo/kde-ambiances.git ~/Projects/kde-ambiances
bash ~/Projects/kde-ambiances/install.sh
```

</details>

<details>
<summary><b>Update</b></summary>
<br>

```
ambiance update
```

Your settings, tiles and shortcuts stay as they are. To check for a new version: `ambiance infos`.

</details>

<details>
<summary><b>Where the files are</b></summary>
<br>

`ambiance infos` shows the version, what is running and all these paths. `ambiance ouvrir` opens the theme's folder.

| What | Where | Open it |
|---|---|---|
| The whole theme (this repo) | `~/.local/share/ambiances-src` | `ambiance ouvrir` |
| Your settings, tiles and pinned items | `~/.config/ambiances` | `ambiance ouvrir reglages` |
| Your screenshots | `Captures` in your Pictures folder (can be changed in the settings) | `ambiance ouvrir captures` |
| The installed dock, pills and control centre | `~/.local/share/ambiances` | |
| Wallpaper images | `~/.local/share/wallpapers/Ambiances` | |
| Temporary files | `~/.cache/ambiances` | |

- `~` is your home folder. Folders starting with a dot are hidden: Ctrl+H shows them in Dolphin.
- Don't move the theme's folder by hand, `ambiance update` would lose track of it. To relocate it, clone it elsewhere and run `install.sh` from there, as shown above.
- Don't edit the installed files in `~/.local/share/ambiances`: the next update replaces them.

</details>

<details>
<summary><b>Remove</b></summary>
<br>

| Command | What goes | What stays |
|---|---|---|
| `ambiance uninstall` | The theme. Your previous theme, your taskbar and the original login screen come back | Your settings and the theme's folder, so you can reinstall |
| `ambiance uninstall tout` | All of the above, plus your settings, the clipboard history and the theme's folder. It asks for confirmation (type `oui` or `yes`) | Your screenshots |

Log out and back in to finish.

- To reinstall after a plain `uninstall`: `bash ~/.local/share/ambiances-src/install.sh`
- A repo cloned elsewhere is never deleted.
- The packages installed with the theme stay, other apps may use them. The list is at the top of `module-installer.sh`.

</details>

<details>
<summary><b>Every command</b></summary>
<br>

`ambiance aide` prints this list in the terminal (in French).

| Command | Effect |
|---|---|
| **Look** | |
| `ambiance infos` | Version, current ambiance, what is running, where the folders are |
| `ambiance ouvrir` | Opens the theme's folder (or `ambiance ouvrir reglages` for settings, `ambiance ouvrir captures` for screenshots) |
| `ambiance dossier` | Prints only the path of the theme's folder |
| `ambiance version` | Prints the version |
| `ambiance diag` | CPU and memory used by each part of the theme |
| `ambiance journal` | The theme's latest log messages, if something goes wrong |
| **Change** | |
| `ambiance set lofi` | Switch ambiance (sakura, foret, neon, encre, lofi, golden, course, abysses, aurore, kiku, hanabi, chocolat) |
| `ambiance next` | Next ambiance |
| `ambiance default chocolat` | Ambiance at startup |
| `ambiance police Inter` | System font (`ambiance police` alone: the ambiance's) |
| `ambiance verrou essai` | Try the ambiances lock screen in a window |
| `ambiance verrou activer` / `desactiver` | Turn it on, or go back to KDE's |
| **Maintain** | |
| `ambiance update` | Update |
| `ambiance retour` | Put the previous version back, even offline (`ambiance retour 4.5.0` to pick one) |
| `ambiance versions` | Versions kept on your PC: the last 3 |
| `ambiance sauver` / `sauvegardes` / `reprendre <name>` | Back up your settings, list the backups, restore one |
| `ambiance uninstall` / `uninstall tout` | Remove the theme, or absolutely everything |

</details>

<details>
<summary><b>The desktop: pills and dock</b></summary>
<br>

- **At the top**, rest the mouse on the edge for a moment: only the pill above it comes down.
  - Left: virtual desktops. Click to switch, "+" to add one, scroll for the next one, right-click to rename or delete.
  - Centre: the time and the current mode. Rest on it: today's sky fills the pill, with your city's weather and your next appointment. While music plays: the cover, the track, a bar that ripples with the sound, and today's sky with your city's real weather. Pick the animation in Settings > Pills and dock (glow, waves, both, vinyl, fireflies). Click: the control centre. Right-click: the agenda.
  - Right: music, network, sound, screen, notifications and background apps.
- **At the bottom**, the dock rises when the mouse stays on the edge. Icons grow under the cursor. A dot under an open app, a badge with the number of windows from 2. With several windows, a click shows the list, with a live preview and the state of each one; stay on a row to see that window alone, or hit "Spread out". Scrolling switches between them. Right-click to pin or unpin.
- In fullscreen games, nothing slides in on its own.

</details>

<details>
<summary><b>The control centre</b></summary>
<br>

| Page | Default tiles |
|---|---|
| Home | profile, power, energy profile, quick toggles, volume and brightness, music, modes, weather, device batteries, Pomodoro |
| Agenda | notifications, calendar, upcoming events, tasks, world clocks |
| Audio | per-app mixer, sound output, microphone |
| System | CPU, GPU, RAM, VRAM gauges, graphs, temperatures, fans, drives, processes, updates |
| Apps | Steam, OBS, GameMode, Discord, Firefox, screenshots |

Rest the cursor on anything: a bubble says what it is and what it does. The pencil enters edit mode: move, resize, remove, add from the catalog. Ctrl+Z undoes, and an "Undo" banner shows up after each removal. The **modes** (Normal, Game, Video, Work, Custom) set several things at once: do not disturb, hidden dock, Performance profile, no sleep, night light…

**Prayer reminders** (Settings > Prayers, off by default): the middle pill lets you know at each prayer time, and 5, 10 or 15 minutes before if you like. Times are computed on your PC, for the weather city or another one, in its time zone. The reminder shows even in full screen, in a game or in Do not disturb. A soft sound comes with it (three to choose from, or none): whatever you're listening to dips, then comes back. You pick the calculation method, adjust each prayer to the minute to match your mosque, and can use your own adhan file. The "Prayers" tile shows the whole day.

**Ramadan**: it turns on by itself on the first day if prayer reminders are on. The pill counts down the last hour before iftar (or the whole day, your choice), and a reminder comes before suhoor ends. For the date, the theme follows what is announced in your country when known, otherwise the Umm al-Qura calendar or the country's habit, and it asks you to confirm the evening before. You can also follow Saudi Arabia, or shift by a day.

**Five styles** (Settings > Pills and dock): Classic to start with, all flat, then Glass for clear buttons, Minimal, Thin line, and Tinted which colours everything after the wallpaper. The blur and the shapes stay the same.

**The ambiance follows the day** (Settings > Ambiances, off by default): one ambiance for the morning, the afternoon, the late afternoon and the night, following your city's sun or your own hours.

**Updates** (Settings > Updates): the pill tells you when a version is out, and nothing installs without your click. The last 3 versions stay on your PC so you can go back, and your settings are backed up before every install.

</details>

<details>
<summary><b>Light on resources</b></summary>
<br>

- The animated wallpaper runs whenever the desktop can be seen and pauses when it's invisible (fullscreen, locked screen). After five minutes paused, it frees its memory.
- It also pauses when a maximised window hides it completely, and behind the control centre.
- Three profiles in Settings > Power use: Full (60 frames per second), Light (30, and paused after three minutes without touching the PC), or Automatic, which picks Light on a laptop.
- The sound effect only runs when sound is playing.
- `ambiance diag` shows what each part of the theme uses.

</details>

<details>
<summary><b>Shortcuts</b></summary>
<br>

| Shortcut | Action |
|---|---|
| Meta | Launcher and search (also Meta+Space, Alt+Space) |
| Meta+C | Control centre |
| Meta+V | Clipboard |
| Meta+/ or Meta+F1 | Shortcut cheat sheet |
| Meta+Shift+A | Next ambiance |
| Meta+J | Next mode (Normal, Game, Video…) |
| Meta+L | Lock |
| Ctrl+Alt+Del | Leave: sleep, log out, restart, shut down |
| Meta+Ctrl+← / → | Previous / next desktop |
| Print, Meta+Shift+S | Screenshots |
| Meta+Shift+R | Screen recording |
| Esc | Close what's open |

</details>

<details>
<summary><b>Troubleshooting</b></summary>
<br>

| Problem | Fix |
|---|---|
| You can't find the theme's folder | `ambiance ouvrir` |
| `ambiance`: command not found | `~/.local/bin/ambiance infos`. If that fails too, run the install command again |
| Your PC runs hot or loud | Settings > Power use, pick Light (already the automatic choice on a laptop) |
| TUXEDO OS: the dock is gone after a system update | `ambiance reparer` |
| You don't like the theme | `ambiance uninstall`, then log out |
| Empty desktop, no bar or dock | Alt+F2, type `konsole`, then `ambiance uninstall` |
| Lock screen refuses your password | Ctrl+Alt+F3, log in, `loginctl unlock-sessions`, then Ctrl+Alt+F1 (or F2) |
| Broken graphical session | Ctrl+Alt+F3, log in, `ambiance uninstall`, then `sudo reboot` |

To report a problem, open an issue with the output of `ambiance infos` and `ambiance journal`.

</details>

<br>

<div align="center">

A bug, an idea, a 13th world to suggest? [Open an issue](https://github.com/Fram-sudo/kde-ambiances/issues). And if you like the theme, a star is always nice.

</div>

## Credits

Made by **Framana** ([Fram-sudo](https://github.com/Fram-sudo)). Code under the MIT license. Built with [Quickshell](https://quickshell.org). Google Fonts (OFL license), downloaded during installation. Weather by [Open-Meteo](https://open-meteo.com), no account needed. App icons in the demo: [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) (GPL-3.0).
