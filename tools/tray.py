#!/usr/bin/env python3
"""Allège la zone de notification de la barre du haut : seulement les icônes des applis
(Discord, Steam...), les notifications (cachées, elles restent nécessaires pour les bulles)
et les clés USB. Le Wi-Fi, le son, etc. sont déjà dans la pastille de droite.
À lancer Plasma arrêté :  systemctl --user stop plasma-plasmashell ; python3 tools/tray.py ; systemctl --user start plasma-plasmashell"""
import os, re, subprocess

F = os.path.expanduser("~/.config/plasma-org.kde.plasma.desktop-appletsrc")
try:
    lines = open(F, encoding="utf-8").read().splitlines()
except FileNotFoundError:
    raise SystemExit("Pas de configuration Plasma trouvée.")
cur, ids = None, []
for l in lines:
    m = re.match(r"^\[Containments\]\[(\d+)\]$", l.strip())
    if m:
        cur = m.group(1)
        continue
    if l.startswith("["):
        cur = None
    elif cur and l.strip() == "plugin=org.kde.plasma.private.systemtray":
        ids.append(cur)
if not ids:
    raise SystemExit("Zone de notification introuvable dans la configuration.")
for i in ids:
    for key, val in [("extraItems", "org.kde.plasma.notifications,org.kde.plasma.devicenotifier"),
                     ("knownItems", "org.kde.plasma.notifications,org.kde.plasma.devicenotifier"),
                     ("hiddenItems", "org.kde.plasma.notifications"),
                     ("shownItems", "")]:
        subprocess.run(["kwriteconfig6", "--file", F, "--group", "Containments", "--group", i, "--group", "General",
                        "--key", key, val], check=False)
print("Zone de notification allégée (" + ", ".join(ids) + ").")
