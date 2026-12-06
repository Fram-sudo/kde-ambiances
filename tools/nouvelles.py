#!/usr/bin/env python3
"""Kiku, Hanabi et Chocolat : jetons (coque + fond d'écran), schémas de couleurs, styles Plasma,
versions sombres (Kiku, Chocolat), curseurs (attente thématisée) et thèmes globaux.

Palettes, polices et curseurs validés sur la maquette. Relancer seulement si une de ces trois
ambiances change. Utilise build.py (dépôt d'origine des ambiances) et tools/cursors.py.
"""
import json, os, re, shutil, subprocess, sys, tempfile
sys.path.insert(0, "/home/claude/ambiances/tools")
import build as B

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def a2(alpha, c):
    return "#%02x%s" % (alpha, c.lstrip("#"))


NEW = [
    {"id": "kiku", "name": "Kiku", "bg": "#faf4e8", "tx": "#3a2418", "mu": "#6f5444", "surf": a2(0xeb, "#fffaf1"), "tl": a2(0x0f, "#a8480c"),
     "track": a2(0xff, "#ecdcc6"), "bd": a2(0x29, "#a8480c"), "acc": "#a8480c", "af": "#ffffff", "radius": 22, "radiusTile": 16,
     "fontBody": "Zen Maru Gothic", "fontDisplay": "Zen Old Mincho", "tint": a2(0x8c, "#faf4e8"), "swatch": ["#a8480c", "#faf4e8"],
     "wallBlobs": [], "wallLinear": None, "cursor": "#a8480c", "light": True, "motif": "none",
     "dark": {"bg": "#1b120c", "surf": a2(0xdb, "#2a1d14"), "tx": "#f7eedd", "mu": "#c9b49c", "acc": "#f0a53a", "af": "#1b120c",
              "track": a2(0xff, "#3a2a1d"), "tl": "#0fffffff", "bd": a2(0x33, "#f0a53a"), "tint": a2(0x80, "#1b120c"), "cursor": "#f0a53a", "light": False}},
    {"id": "hanabi", "name": "Hanabi", "bg": "#0b1030", "tx": "#eef0ff", "mu": "#aab1da", "surf": a2(0xdb, "#161c46"), "tl": "#0fffffff",
     "track": a2(0xff, "#262d60"), "bd": a2(0x4c, "#ffb648"), "acc": "#ffb648", "af": "#1a1230", "radius": 24, "radiusTile": 16,
     "fontBody": "M PLUS Rounded 1c", "fontDisplay": "Mochiy Pop One", "tint": a2(0x8c, "#0b1030"), "swatch": ["#ffb648", "#0b1030"],
     "wallBlobs": [], "wallLinear": None, "cursor": "#ffb648", "light": False, "motif": "none",
     "clockWeight": 400},   # Mochiy Pop One n'existe qu'en normal : pas de faux gras sur l'heure
    {"id": "chocolat", "name": "Chocolat", "bg": "#f6ece0", "tx": "#3b2519", "mu": "#6e5240", "surf": a2(0xeb, "#fffaf4"), "tl": a2(0x0f, "#8a4523"),
     "track": a2(0xff, "#eadbc8"), "bd": a2(0x29, "#8a4523"), "acc": "#8a4523", "af": "#ffffff", "radius": 26, "radiusTile": 18,
     "fontBody": "Nunito", "fontDisplay": "Fraunces", "tint": a2(0x8c, "#f6ece0"), "swatch": ["#8a4523", "#f6ece0"],
     "wallBlobs": [], "wallLinear": None, "cursor": "#8a4523", "light": True, "motif": "none",
     # le fond d'écran est une scène de nuit : l'heure du bureau reste claire
     "clockTx": "#fbefe0", "clockMu": "#ecd6bd", "clockHalo": "#cc28140a",
     "dark": {"bg": "#1e140e", "surf": a2(0xdb, "#2d1f16"), "tx": "#f6ece0", "mu": "#cbb39c", "acc": "#e0975c", "af": "#1e140e",
              "track": a2(0xff, "#3d2b1f"), "tl": "#0fffffff", "bd": a2(0x33, "#e0975c"), "tint": a2(0x80, "#1e140e"), "cursor": "#e0975c", "light": False}},
]
IDS = [a["id"] for a in NEW]


def jetons(path, with_dark):
    src = open(path, encoding="utf-8").read()
    m = re.search(r"var list = (\[.*?\]);\n", src, re.S)
    lst = [a for a in json.loads(m.group(1)) if a["id"] not in IDS]
    for a in NEW:
        e = dict(a)
        if not with_dark:
            e.pop("dark", None)
        lst.append(e)
    src = src[:m.start(1)] + json.dumps(lst, ensure_ascii=False, indent=1) + src[m.end(1):]
    open(path, "w", encoding="utf-8").write(src)


def style(v, vid, title):
    cf = B.colors_file(v)
    if title != v["name"]:
        cf = cf.replace(f"Name=Ambiance {v['name']}", f"Name=Ambiance {title}")
    cap = vid[0].upper() + vid[1:]
    if vid.endswith("sombre"):
        cap = vid[:-6].capitalize() + "Sombre"
    open(os.path.join(ROOT, "color-schemes", f"Ambiance{cap}.colors"), "w").write(cf)
    dt = os.path.join(ROOT, "desktoptheme", "ambiance-" + vid)
    shutil.rmtree(dt, ignore_errors=True)
    os.makedirs(dt)
    open(os.path.join(dt, "colors"), "w").write(cf)
    B.plasma_style(v, dt)
    json.dump({"KPlugin": {"Id": "ambiance-" + vid, "Name": "Ambiance " + title, "Description": "Style Plasma de l'ambiance " + title,
                           "Authors": [{"Name": "Framana"}], "License": "MIT", "Version": "1.0", "Website": "https://github.com/Fram-sudo/kde-ambiances"},
               "X-Plasma-API": "5.0"}, open(os.path.join(dt, "metadata.json"), "w"), ensure_ascii=False, indent=2)
    open(os.path.join(dt, "plasmarc"), "w").write("[ContrastEffect]\nenabled=false\n\n[BlurBehindEffect]\nenabled=false\n\n[AdaptiveTransparency]\nenabled=false\n")


# ---------------------------------------------------------------- curseurs : l'attente à la couleur de l'ambiance
def busy(kind, f, i, cx, cy, s=1.0):
    """Petit motif qui tourne (12 images) : chrysanthème, étincelle, tasse qui fume."""
    g = f"<g transform='translate({cx},{cy}) scale({s})'><circle r='7.6' fill='white'/>"
    if kind == "kiku":
        g += f"<g transform='rotate({i * 30})'>" + "".join(
            f"<path d='M0,-1.6 C1.1,-3 1,-5.2 0,-6.4 C-1,-5.2 -1.1,-3 0,-1.6Z' fill='{f}' transform='rotate({a})' opacity='{.3 + .7 * (k / 11):.2f}'/>"
            for k, a in enumerate(range(0, 360, 30))) + f"</g><circle r='1.4' fill='{f}'/>"
    elif kind == "hanabi":
        g += f"<g transform='rotate({i * 30})'>" + "".join(
            f"<path d='M0,-2.2 L0,-6' stroke='{f}' stroke-width='1.6' stroke-linecap='round' transform='rotate({a})' opacity='{.25 + .75 * (k / 7):.2f}'/>"
            for k, a in enumerate(range(0, 360, 45))) + "</g><circle r='1.4' fill='#ff6fa3'/>"
    else:
        d = (i % 12) / 12 * 2.4
        g += (f"<path d='M-4,-0.4 H3 V3.4 C3,4.9 2,5.4 1,5.4 H-2 C-3,5.4 -4,4.9 -4,3.4Z' fill='{f}'/>"
              f"<path d='M3,0.6 C5.2,0.6 5.2,3.4 3,3.4' stroke='{f}' stroke-width='1.1' fill='none'/>"
              f"<g opacity='{1 - d / 3:.2f}' transform='translate(0,{-d:.2f})'><path d='M-2,-1.8 C-3,-3 -1,-3.8 -2,-5.2 M1,-1.8 C0,-3 2,-3.8 1,-5.2' "
              f"stroke='{f}' stroke-width='1' fill='none' stroke-linecap='round'/></g>")
    return g + "</g>"


def curseurs():
    src = open(os.path.join(ROOT, "tools", "cursors.py"), encoding="utf-8").read()
    src = src.split("data = json.load")[0]          # seulement la définition des formes en plus
    exec(compile(src, "cursors.py", "exec"), {"__name__": "cursors_defs"})
    out = os.path.join(ROOT, "cursors")
    B.SIZES = [24, 30, 32, 36, 40, 48, 56, 64, 72, 96]
    base_progress, base_wait = B.CURSORS["progress"], B.CURSORS["wait"]
    for a in NEW:
        k = a["id"]
        B.CURSORS["progress"] = (base_progress[0], lambda f, i, k=k: B.svg_arrow(f, busy(k, f, i, 23.5, 23.5)), base_progress[2], 12)
        B.CURSORS["wait"] = (base_wait[0], lambda f, i, k=k: f"<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'>{B.SHADOW}<g filter='url(#s)'>{busy(k, f, i, 16, 16, 1.6)}</g></svg>",
                             base_wait[2], 12)
        print(B.build_cursors(a, out), len(os.listdir(os.path.join(out, "Ambiance-" + k.capitalize(), "cursors"))))
    B.CURSORS["progress"], B.CURSORS["wait"] = base_progress, base_wait


def lnf():
    tmp = tempfile.mkdtemp()
    json.dump({"ambiances": NEW}, open(os.path.join(tmp, "a.json"), "w"), ensure_ascii=False)
    subprocess.run([sys.executable, os.path.join(ROOT, "tools", "gen_lnf.py"), os.path.join(tmp, "a.json"), os.path.join(tmp, "out")], check=True)
    for k in IDS:
        d = os.path.join(ROOT, "lookandfeel", "com.framana.ambiances." + k)
        shutil.rmtree(d, ignore_errors=True)
        shutil.copytree(os.path.join(tmp, "out", "com.framana.ambiances." + k), d)
    shutil.rmtree(tmp)


def main():
    jetons(os.path.join(ROOT, "module", "shell", "Ambiances.js"), True)
    jetons(os.path.join(ROOT, "wallpaper", "contents", "ui", "Ambiances.js"), False)
    for a in NEW:
        style(a, a["id"], a["name"])
        if a.get("dark"):
            v = dict(a, **a["dark"])
            v.pop("dark", None)
            style(v, a["id"] + "sombre", a["name"] + " (sombre)")
    lnf()
    if "--sans-curseurs" not in sys.argv:
        curseurs()


if __name__ == "__main__":
    main()
