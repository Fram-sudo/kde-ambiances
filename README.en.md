# Ambiances

[Français](README.md) · **English**

A complete theme for KDE Plasma 6: 12 ambiances, each with its own animated wallpaper, colors, fonts and cursor. A pill-shaped top bar, a dock, a tile-based control centre, a launcher and a clipboard manager. Everything changes at once when you switch ambiance.

![Tour of the 12 ambiances](docs/media/tour-des-ambiances.webp)

[HD video](docs/media/tour-des-ambiances.mp4)

> The videos on this page are generated from the theme's real code. The numbers and files shown are examples. The interface follows your system language (French or English); the videos show it in French.

## Install

You need an Arch-based distribution (CachyOS, EndeavourOS, Manjaro…) with **KDE Plasma 6 in a Wayland session**. Open a terminal and paste:

```
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Fram-sudo/kde-ambiances/main/install.sh)"
```

The script checks your setup before touching anything. It asks for your password once, to install a few packages (Quickshell, cava, cliphist…). Everything else goes into your home folder. When it's done, log out and back in.

On CachyOS the terminal runs fish: the command above works as is.

| To | Command |
|---|---|
| Update | `ambiance update` |
| Remove everything | `ambiance uninstall` (Breeze and your previous taskbar come back) |
| Show the version | `ambiance version` |

## The 12 ambiances

| | | |
|---|---|---|
| ![Sakura](docs/media/fonds/sakura.jpg) **Sakura** | ![Forêt](docs/media/fonds/foret.jpg) **Forêt** (forest) | ![Néon](docs/media/fonds/neon.jpg) **Néon** |
| ![Encre](docs/media/fonds/encre.jpg) **Encre** (ink) | ![Lo-fi](docs/media/fonds/lofi.jpg) **Lo-fi** | ![Golden hour](docs/media/fonds/golden.jpg) **Golden hour** |
| ![Course de rue](docs/media/fonds/course.jpg) **Course de rue** (street race) | ![Abysses](docs/media/fonds/abysses.jpg) **Abysses** | ![Aurore](docs/media/fonds/aurore.jpg) **Aurore** (aurora) |
| ![Kiku](docs/media/fonds/kiku.jpg) **Kiku** | ![Hanabi](docs/media/fonds/hanabi.jpg) **Hanabi** | ![Chocolat](docs/media/fonds/chocolat.jpg) **Chocolat** |

Each ambiance changes everything together: KDE and app colors, the animated wallpaper with its big clock, fonts, cursor (with its own busy cursor), splash screen, lock screen and login screen. Sakura, Encre, Golden hour, Kiku and Chocolat also have a dark version with the same wallpaper.

The wallpapers are drawn live at 60 frames per second. Each one has its own video: [Sakura](docs/media/fonds/sakura.mp4) · [Forêt](docs/media/fonds/foret.mp4) · [Néon](docs/media/fonds/neon.mp4) · [Encre](docs/media/fonds/encre.mp4) · [Lo-fi](docs/media/fonds/lofi.mp4) · [Golden hour](docs/media/fonds/golden.mp4) · [Course de rue](docs/media/fonds/course.mp4) · [Abysses](docs/media/fonds/abysses.mp4) · [Aurore](docs/media/fonds/aurore.mp4) · [Kiku](docs/media/fonds/kiku.mp4) · [Hanabi](docs/media/fonds/hanabi.mp4) · [Chocolat](docs/media/fonds/chocolat.mp4)

## What it looks like

### The greeting

![Greeting](docs/media/accueil.webp)

[HD video](docs/media/accueil.mp4)

When you log in, "Bonjour" (or "Bonsoir" after 6 pm) is written letter by letter with your first name while KDE loads. The name comes from your account, there is nothing to set. Then the desktop fades in, on your default ambiance.

### The desktop: pills and dock

![Desktop](docs/media/bureau.webp)

[HD video](docs/media/bureau.mp4)

The Plasma taskbar makes way for three pills at the top and a dock at the bottom. They stay hidden until you need them:

- **At the top**, rest the mouse on the edge for a moment: only the pill above it comes down.
  - Left: virtual desktops. Click to switch, "+" to add one, scroll for the next one, right-click to rename or delete.
  - Centre: the time and the current mode. Click opens the control centre, right-click opens the agenda.
  - Right: music, network, sound, screen, notifications and background apps. Left-click for a small panel, right-click for KDE settings, scroll on the sound icon for volume.
- **At the bottom**, the dock rises when the mouse stays on the edge. Icons grow under the cursor. A dot under an app means it is open. Right-click to pin or unpin.

In fullscreen games, nothing slides in on its own.

### The control centre (Meta+C)

Five pages of tiles:

| Page | Default tiles |
|---|---|
| Home | profile, power, energy profile, quick toggles (Wi-Fi, Bluetooth, night light, do not disturb, mic, VPN, timer, phone), volume and brightness, music player, modes, weather, device batteries, Pomodoro |
| Agenda | notifications, calendar, upcoming events, tasks, world clocks |
| Audio | per-app mixer, sound output, microphone |
| System | CPU, GPU, RAM, VRAM gauges, graphs, temperatures, fans, drives, processes, updates, kernel, latency |
| Apps | Steam, OBS, GameMode, Discord, Firefox, screenshots |

The **modes** (Normal, Game, Video, Work, Custom) set several things at once: do not disturb, hidden dock, Performance profile, no sleep, night light, quiet Discord… The gear next to them lets you choose what each one does. You can keep several **layouts** and switch between them in one click.

The gauges show real usage in %, with the temperature below. Sizes use binary units (GiB), like Dolphin and KDE's System Monitor.

### Switching ambiance

![Switching ambiance](docs/media/ambiance.webp)

[HD video](docs/media/ambiance.mp4)

The colored dots at the top of the control centre switch ambiance. A veil covers the screen, everything changes underneath, then the veil lifts. The sun/moon button switches to the dark version when there is one. Keyboard: Meta+Shift+A for the next ambiance.

The **default ambiance** (Settings > General) comes back at every login, even if you switched in between.

### The tile editor

![Editor](docs/media/editeur.webp)

[HD video](docs/media/editeur.mp4)

The pencil enters edit mode. Only there can you move a tile by dragging it (the others make room), resize it freely from its corner, remove it with the cross, or add new ones from the catalog. Ctrl+Z undoes. If you remove a tile by mistake, an "Undo" banner shows up for a few seconds. Same for a deleted task or a note cleared all at once.

### Settings

![Settings](docs/media/reglages.webp)

[HD video](docs/media/reglages.mp4)

The gear opens the settings. The search bar finds a setting by name. A few of them:

- **Profile picture**, also used by the lock screen and the KDE session.
- **Default ambiance** at startup.
- **Wallpaper**: Animated (60 fps), Saver (30 fps, less work), Still (one picture).
- **Animations**: Normal or Reduced (nearly instant).
- **System font**: the ambiance's, or another one such as Inter.
- **Desktop clock**: a different time zone than the computer's, with the city shown.
- **Weather city**, 24-hour or AM/PM, language, accent color intensity.
- **Shortcuts** and hardware **Detection** (screens, gamepads, installed apps).

### The launcher (Meta)

![Launcher](docs/media/lanceur.webp)

[HD video](docs/media/lanceur.mp4)

Meta alone (or Meta+Space, or Alt+Space) opens the launcher. Pinned and most-used apps are at the top. Typing searches the apps, and a calculation like `12*7` gives the result, copied with Enter. "Search everywhere" hands over to KDE's search (files, settings…).

### The clipboard (Meta+V)

![Clipboard](docs/media/presse-papiers.webp)

[HD video](docs/media/presse-papiers.mp4)

The history of what you copied, text and images with a thumbnail. Arrows and Enter to paste again, Delete to remove an entry, search to filter. "Clear all" empties the history: the first click arms the button, the second confirms.

### Logging out safely

![Logging out](docs/media/fermeture.webp)

[HD video](docs/media/fermeture.mp4)

Before shutting down, restarting or logging out, the theme checks whether something is in the way: an update in progress, an unsaved document. If so, it tells you before cutting anything off, with a way to jump to the window concerned. Otherwise the ambiance veil comes down and off you go.

### The cheat sheet (Meta+/)

![Cheat sheet](docs/media/aide.webp)

[HD video](docs/media/aide.mp4)

Every shortcut on one screen. On keyboards where "/" needs Shift (AZERTY), Meta+F1 does the same.

## Light on resources

- The animated wallpaper runs whenever the desktop can be seen. It only **pauses** when it's invisible: fullscreen on every screen, or a locked screen. After a minute paused, it even frees its memory.
- On a laptop **on battery**, it switches to Saver and back to your setting on AC. This can be turned off in Settings > On battery.
- The sound bars only run when sound is playing.
- `ambiance diag` shows what each part of the theme uses (CPU and RAM).

## Shortcuts

| Shortcut | Action |
|---|---|
| Meta | Launcher and search (also Meta+Space, Alt+Space) |
| Meta+C | Control centre |
| Meta+V | Clipboard |
| Meta+/ or Meta+F1 | Shortcut cheat sheet |
| Meta+Shift+A | Next ambiance |
| Meta+J | Next mode (Normal, Game, Video…) |
| Meta+L | Lock |
| Meta+Ctrl+← / → | Previous / next desktop |
| Meta+Ctrl+1 … 4 | Go to desktop 1 to 4 |
| Print | Spectacle |
| Meta+Shift+S | Capture a region |
| Meta+Print | Capture the window |
| Shift+Print | Capture the whole screen |
| Meta+Shift+R | Screen recording |
| Esc | Close what's open |
| Ctrl+Z | Undo in the tile editor |

## The `ambiance` command

| Command | Effect |
|---|---|
| `ambiance set lofi` | Switch ambiance (sakura, foret, neon, encre, lofi, golden, course, abysses, aurore, kiku, hanabi, chocolat) |
| `ambiance next` | Next ambiance |
| `ambiance default chocolat` | Ambiance at startup |
| `ambiance police Inter` | System font (`ambiance police` alone: the ambiance's) |
| `ambiance diag` | CPU and RAM of each part of the theme |
| `ambiance update` | Update |
| `ambiance uninstall` | Remove everything |

## Troubleshooting

| Problem | Fix |
|---|---|
| You don't like the theme | `ambiance uninstall`, then log out |
| Empty desktop, no bar or dock | Alt+F2 opens KDE search, type `konsole`, then `ambiance uninstall` |
| Lock screen refuses your password | Ctrl+Alt+F3, log in on the text console, `loginctl unlock-sessions`, then Ctrl+Alt+F1 (or F2) |
| Broken graphical session | Ctrl+Alt+F3, log in, `ambiance uninstall`, then `sudo reboot` |

To report a problem, open an issue with the output of:

```
ambiance version
systemctl --user status ambiances-shell ambiances-bridge --no-pager | tail -20
journalctl --user -u ambiances-shell -n 30 --no-pager
```

## Credits

Made by **Framana** ([Fram-sudo](https://github.com/Fram-sudo)). Code under the MIT license.

Built with [Quickshell](https://quickshell.org) for the bar, the dock and the control centre. Fonts come from Google Fonts (OFL license) and are downloaded during installation. Weather comes from [Open-Meteo](https://open-meteo.com), no account needed.
