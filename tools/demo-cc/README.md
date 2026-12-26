# Banc d'essai de la coque

Le QML de `module/shell`, chargé par Qt sans KDE ni Quickshell : pour voir une page ou tester un changement
sans toucher à son bureau. `render.py` en fait des images.

```sh
pip install PySide6 pillow
python3 tools/demo-cc/render.py sakura     # une ambiance ; sans rien : toutes
```

Il faut les polices des ambiances installées (sinon Qt en prend une autre) et les icônes Papirus
(`ICONS=/chemin/vers/les/svg` pour un autre dossier).

- `qs/` : des modules Quickshell de remplacement, juste ce qu'il faut pour que la coque se charge.
- `replies.js` : les réponses de `ambiance-helper` (le PC, la météo, les processus...).
- `scene.qml.in` : la scène de test (fenêtres ouvertes, bureaux).

La démo en ligne (`demo/`) n'en dépend plus : c'est une page web à part.
