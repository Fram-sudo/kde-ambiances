#!/usr/bin/env python3
"""Version sombre des ambiances claires (Sakura, Encre, Golden hour).

Même accent, même police, même fond d'écran ; seul le reste passe en sombre : schéma de couleurs
KDE, style Plasma, et la palette « dark » ajoutée aux jetons de la coque (module/shell/Ambiances.js).
Sorties : color-schemes/Ambiance<Id>Sombre.colors, desktoptheme/ambiance-<id>sombre/.
Utilise les fonctions de build.py (dépôt d'origine des ambiances).
"""
import colorsys, json, os, re, sys
sys.path.insert(0, "/home/claude/ambiances/tools")
import build as B

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JS = os.path.join(ROOT, "module", "shell", "Ambiances.js")


def hls(c):
    r, g, b = [x / 255 for x in B.solid(c)]
    return colorsys.rgb_to_hls(r, g, b)


def from_hls(h, l, s):
    return "#%02x%02x%02x" % tuple(round(x * 255) for x in colorsys.hls_to_rgb(h, max(0, min(1, l)), max(0, min(1, s))))


def lum(c):
    def ch(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = B.solid(c)
    return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b)


def contrast(a, b):
    x, y = sorted([lum(a), lum(b)], reverse=True)
    return (x + 0.05) / (y + 0.05)


def dark_of(a):
    h_acc, l_acc, s_acc = hls(a["acc"])
    h_bg, _, s_bg = hls(a["bg"])
    bg = from_hls(h_acc, 0.085, min(0.35, s_acc * 0.45))           # fond : la teinte de l'accent, très sombre
    surf_c = from_hls(h_acc, 0.13, min(0.3, s_acc * 0.4))
    tx = from_hls(h_bg, 0.94, min(0.6, s_bg))                         # texte : la couleur du fond clair d'origine
    mu = "#%02x%02x%02x" % B.mix(tx, bg, 0.66)
    acc = a["acc"]
    l = l_acc
    while contrast(acc, bg) < 5.0 and l < 0.85:                       # accent éclairci jusqu'à bien se lire
        l += 0.02
        acc = from_hls(h_acc, l, s_acc)
    af = from_hls(h_acc, 0.08, 0.3) if contrast(acc, "#000000") > contrast(acc, "#ffffff") else "#ffffff"
    a2 = lambda alpha, c: "#%02x%s" % (alpha, c.lstrip("#"))
    return {
        "bg": bg, "tx": tx, "mu": mu, "acc": acc, "af": af,
        "surf": a2(0xdb, surf_c), "tl": "#0fffffff", "track": "#1affffff", "bd": a2(0x33, acc),
        "tint": a2(0x80, from_hls(h_acc, 0.05, 0.3)), "cursor": acc, "light": False,
    }


def main():
    src = open(JS, encoding="utf-8").read()
    m = re.search(r"var list = (\[.*?\]);\n", src, re.S)
    lst = json.loads(m.group(1))
    for a in lst:
        if not a.get("light"):
            continue
        d = dark_of(a)
        a["dark"] = d
        v = dict(a, **d)
        v.pop("dark", None)
        vid = a["id"] + "sombre"
        cap = a["id"].capitalize() + "Sombre"
        cf = B.colors_file(v).replace(f"Name=Ambiance {a['name']}", f"Name=Ambiance {a['name']} (sombre)")
        open(os.path.join(ROOT, "color-schemes", f"Ambiance{cap}.colors"), "w").write(cf)
        dt = os.path.join(ROOT, "desktoptheme", "ambiance-" + vid)
        os.makedirs(dt, exist_ok=True)
        open(os.path.join(dt, "colors"), "w").write(cf)
        B.plasma_style(v, dt)
        json.dump({"KPlugin": {"Id": "ambiance-" + vid, "Name": f"Ambiance {a['name']} (sombre)", "Description": f"Style Plasma de l'ambiance {a['name']}, version sombre",
                               "Authors": [{"Name": "Framana"}], "License": "MIT", "Version": "1.0", "Website": "https://github.com/Fram-sudo/kde-ambiances"},
                   "X-Plasma-API": "5.0"}, open(os.path.join(dt, "metadata.json"), "w"), ensure_ascii=False, indent=2)
        open(os.path.join(dt, "plasmarc"), "w").write("[ContrastEffect]\nenabled=false\n\n[BlurBehindEffect]\nenabled=false\n\n[AdaptiveTransparency]\nenabled=false\n")
        print(a["id"], d["bg"], d["tx"], d["acc"], "contraste %.1f" % contrast(d["acc"], d["bg"]), "texte %.1f" % contrast(d["tx"], d["bg"]))
    src = src[:m.start(1)] + json.dumps(lst, ensure_ascii=False, indent=1) + src[m.end(1):]
    open(JS, "w", encoding="utf-8").write(src)


if __name__ == "__main__":
    main()
