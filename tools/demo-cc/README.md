# Captures du centre de contrôle pour la démo

La démo en ligne (`demo/`) montre le vrai centre de contrôle : des captures du QML de `module/shell`,
rendu par Qt hors écran. Une image par ambiance, par langue et par page, plus l'accueil avec la musique
en pause. Après un changement dans le centre de contrôle, on les refait :

```sh
pip install PySide6 pillow
python3 tools/demo-cc/render.py            # toutes les ambiances
python3 tools/demo-cc/render.py sakura     # une seule
```

Il faut les polices des ambiances installées (sinon Qt en prend une autre) et les icônes Papirus
(`ICONS=/chemin/vers/les/svg` pour un autre dossier).

- `qs/` : des modules Quickshell de remplacement, juste ce qu'il faut pour que la coque se charge.
- `replies.js` : les réponses de `ambiance-helper` (le PC, la météo, les processus...) : les données de la démo.
- `scene.qml.in` : la scène de test (fenêtres ouvertes, bureaux).

Les images vont dans `demo/cc/` (WebP en 2x) et leur hauteur dans `demo/cc/meta.json`.
