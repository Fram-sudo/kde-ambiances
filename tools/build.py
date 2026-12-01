#!/usr/bin/env python3
"""Génère tous les fichiers de thème à partir de ambiances/ambiances.json.

Sorties (dans le dépôt, déjà générées, à relancer seulement si tu modifies une ambiance) :
  themes/color-schemes/*.colors         schémas de couleurs KDE
  themes/desktoptheme/ambiance-*/       styles Plasma (couleurs, SVG de Breeze)
  themes/konsole/*.colorscheme          thèmes Konsole
  themes/cursors/Ambiance-*/            thèmes de curseurs (Xcursor)
  shared/Ambiances.js                   jetons pour le widget, le fond d'écran et le verrouillage

Dépendances pour reconstruire : python3, rsvg-convert (paquet librsvg).
"""
import json, os, shutil, struct, subprocess, tempfile, math

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = json.load(open(os.path.join(ROOT, "ambiances", "ambiances.json"), encoding="utf-8"))
AMB = DATA["ambiances"]


def hx(c):
    c = c.lstrip("#")
    if len(c) == 8:  # AARRGGBB
        return int(c[2:4], 16), int(c[4:6], 16), int(c[6:8], 16), int(c[0:2], 16) / 255
    return int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), 1.0


def over(fg, bg):
    r, g, b, a = hx(fg)
    R, G, B, _ = hx(bg)
    return (round(r * a + R * (1 - a)), round(g * a + G * (1 - a)), round(b * a + B * (1 - a)))


def mix(a, b, k):
    A, B = hx(a)[:3], hx(b)[:3]
    return tuple(round(x * k + y * (1 - k)) for x, y in zip(A, B))


def rgb(t):
    return ",".join(str(x) for x in t)


def tohex(t):
    return "#%02x%02x%02x" % t


def solid(c):
    return hx(c)[:3]


# ---------------------------------------------------------------- color schemes
def colors_file(a):
    bg = solid(a["bg"])
    view = over(a["surf"], a["bg"])
    alt = over(a["tl"], tohex(view))
    btn = over(a["track"], a["bg"])
    tx, mu, acc, af = solid(a["tx"]), solid(a["mu"]), solid(a["acc"]), solid(a["af"])
    header = mix(a["bg"], a["tx"], 0.94 if a["light"] else 0.9)
    neg, neu, pos = ((200, 40, 40), (180, 110, 0), (30, 130, 70)) if a["light"] else ((239, 90, 90), (245, 170, 60), (80, 200, 130))
    link = acc

    def group(name, back, alt_back, fg, inactive):
        return f"""[{name}]
BackgroundAlternate={rgb(alt_back)}
BackgroundNormal={rgb(back)}
DecorationFocus={rgb(acc)}
DecorationHover={rgb(acc)}
ForegroundActive={rgb(acc)}
ForegroundInactive={rgb(inactive)}
ForegroundLink={rgb(link)}
ForegroundNegative={rgb(neg)}
ForegroundNeutral={rgb(neu)}
ForegroundNormal={rgb(fg)}
ForegroundPositive={rgb(pos)}
ForegroundVisited={rgb(mix(a['acc'], a['mu'], 0.6))}

"""
    s = ""
    s += group("Colors:Button", btn, mix(tohex(btn), a["bg"], 0.8), tx, mu)
    s += group("Colors:Complementary", solid(a["tx"]) if a["light"] else bg, solid(a["mu"]), solid(a["bg"]) if a["light"] else tx, mu)
    s += group("Colors:Header", header, bg, tx, mu)
    s += group("Colors:Header][Inactive", header, bg, tx, mu)
    s += group("Colors:Selection", acc, mix(a["acc"], a["bg"], 0.8), af, mix(a["af"], a["acc"], 0.7))
    s += group("Colors:Tooltip", view, bg, tx, mu)
    s += group("Colors:View", view, alt, tx, mu)
    s += group("Colors:Window", bg, header, tx, mu)
    s += f"""[ColorEffects:Disabled]
Color={rgb(bg)}
ColorAmount=0.3
ColorEffect=2
ContrastAmount=0.5
ContrastEffect=1
IntensityAmount=0
IntensityEffect=0

[ColorEffects:Inactive]
ChangeSelectionColor=false
Enable=false

[General]
ColorScheme=Ambiance{a['id'].capitalize()}
Name=Ambiance {a['name']}
shadeSortColumn=true

[KDE]
contrast=4

[WM]
activeBackground={rgb(header)}
activeBlend={rgb(tx)}
activeForeground={rgb(tx)}
inactiveBackground={rgb(bg)}
inactiveBlend={rgb(mu)}
inactiveForeground={rgb(mu)}
"""
    return s


# ---------------------------------------------------------------- konsole
def konsole(a):
    dark = not a["light"]
    pal = ["#1e1e24", "#e5484d", "#46a758", "#e2a336", "#3e7bfa", "#b65ad6", "#12a594", "#c9c9d1"] if not dark else \
          ["#2b2b33", "#ff6b6b", "#7ad98a", "#f5c46b", "#7aa7ff", "#d98bf2", "#5fd4c6", "#e4e4ea"]
    bright = ["#5c5c66", "#ff7a7f", "#6fd283", "#f2c25c", "#6fa0ff", "#cf86ee", "#3fc7b5", "#ffffff"] if dark else \
             ["#4d4d57", "#c4303a", "#2f8a43", "#b67b10", "#2a62d8", "#9440b6", "#0b7f72", "#1e1e24"]
    pal[5] = a["acc"]
    lines = ["[General]", f"Description=Ambiance {a['name']}", "Blur=true", "Opacity=0.94", "",
             "[Background]", "Color=" + rgb(solid(a["bg"])), "", "[BackgroundIntense]", "Color=" + rgb(solid(a["bg"])), "",
             "[Foreground]", "Color=" + rgb(solid(a["tx"])), "", "[ForegroundIntense]", "Color=" + rgb(solid(a["tx"])), ""]
    for i in range(8):
        lines += [f"[Color{i}]", "Color=" + rgb(solid(pal[i])), "", f"[Color{i}Intense]", "Color=" + rgb(solid(bright[i])), ""]
    return "\n".join(lines)


# ---------------------------------------------------------------- cursors (Xcursor writer)
ARROW = "M6 3 L6 23.6 L10.3 19.8 L12.5 25 Q13.5 27.4 15.9 26.5 L17 26 Q19.3 25 18.3 22.7 L16.2 17.9 L22 17.9 Z"
SHADOW = "<defs><filter id='s' x='-30%' y='-30%' width='160%' height='160%'><feDropShadow dx='0' dy='1.2' stdDeviation='1.1' flood-opacity='.4'/></filter></defs>"


def svg_arrow(fill, extra=""):
    return f"<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'>{SHADOW}<g filter='url(#s)'><path d='{ARROW}' fill='{fill}' stroke='white' stroke-width='2.6' stroke-linejoin='round'/>{extra}</g></svg>"


def ring(cx, cy, r, fill, angle, w=2.6):
    # background ring + rotating accent arc
    a0 = math.radians(angle)
    a1 = a0 + math.radians(250)
    x0, y0 = cx + r * math.cos(a0), cy + r * math.sin(a0)
    x1, y1 = cx + r * math.cos(a1), cy + r * math.sin(a1)
    return (f"<circle cx='{cx}' cy='{cy}' r='{r + w / 2 + 1.3}' fill='white'/>"
            f"<circle cx='{cx}' cy='{cy}' r='{r}' fill='none' stroke='{fill}' stroke-opacity='.25' stroke-width='{w}'/>"
            f"<path d='M{x0:.2f} {y0:.2f} A{r} {r} 0 1 1 {x1:.2f} {y1:.2f}' fill='none' stroke='{fill}' stroke-width='{w}' stroke-linecap='round'/>")


def svg_wait(fill, angle):
    return f"<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'>{SHADOW}<g filter='url(#s)'>{ring(16, 16, 8.5, fill, angle, 3.2)}</g></svg>"


def svg_text(fill):
    p = "M11 5 Q16 5 16 8 Q16 5 21 5 M16 8 L16 24 M11 27 Q16 27 16 24 Q16 27 21 27 M13 16 L19 16"
    return (f"<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'>{SHADOW}<g filter='url(#s)'>"
            f"<path d='{p}' fill='none' stroke='white' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/>"
            f"<path d='{p}' fill='none' stroke='{fill}' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'/></g></svg>")


def svg_hand(fill):
    shapes = ("<rect x='11' y='2.5' width='5.2' height='15' rx='2.6'/>"
              "<rect x='15.4' y='10.6' width='4.4' height='9' rx='2.2'/>"
              "<rect x='19.2' y='11.8' width='4.2' height='9' rx='2.1'/>"
              "<rect x='9' y='13.5' width='14.4' height='14' rx='5'/>"
              "<rect x='5.2' y='14.2' width='5' height='9.5' rx='2.5' transform='rotate(-32 7.7 19)'/>")
    return (f"<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'>{SHADOW}<g filter='url(#s)'>"
            f"<g fill='white' stroke='white' stroke-width='2.6' stroke-linejoin='round'>{shapes}</g>"
            f"<g fill='{fill}'>{shapes}</g></g></svg>")


def render(svg, size, tmp):
    src = os.path.join(tmp, "c.svg")
    out = os.path.join(tmp, "c.rgba")
    open(src, "w").write(svg)
    png = os.path.join(tmp, "c.png")
    subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), "-o", png, src], check=True)
    from PIL import Image
    im = Image.open(png).convert("RGBA")
    px = []
    for r, g, b, a in (im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata()):  # Xcursor wants premultiplied ARGB
        px.append((a << 24) | ((r * a // 255) << 16) | ((g * a // 255) << 8) | (b * a // 255))
    return im.size, px


def xcursor(frames_by_size):
    """frames_by_size: {nominal: [(w,h,xhot,yhot,delay,pixels), ...]}"""
    chunks = []
    for size, frames in sorted(frames_by_size.items()):
        for (w, h, xh, yh, delay, px) in frames:
            chunks.append((size, struct.pack("<9I", 36, 0xFFFD0002, size, 1, w, h, xh, yh, delay) + struct.pack("<%dI" % len(px), *px)))
    ntoc = len(chunks)
    header = struct.pack("<4sIII", b"Xcur", 16, 0x10000, ntoc)
    pos = 16 + ntoc * 12
    toc = b""
    body = b""
    for size, data in chunks:
        toc += struct.pack("<III", 0xFFFD0002, size, pos + len(body))
        body += data
    return header + toc + body


CURSORS = {
    "default": (["left_ptr", "arrow", "top_left_arrow", "left_arrow"], lambda f, i: svg_arrow(f), (6, 3), 1),
    "progress": (["left_ptr_watch", "half-busy", "3ecb610c1bf2410f44200f48c40d3599", "08e8e1c95fe2fc01f976f1e063a24ccd"],
                 lambda f, i: svg_arrow(f, ring(24, 24, 4.6, f, i * 30, 2.4)), (6, 3), 12),
    "wait": (["watch"], lambda f, i: svg_wait(f, i * 30), (16, 16), 12),
    "text": (["xterm", "ibeam"], lambda f, i: svg_text(f), (16, 16), 1),
    "pointer": (["hand1", "hand2", "pointing_hand", "e29285e634086352946a0e7090d73106", "9d800788f1b08800ae810202380a0822"], lambda f, i: svg_hand(f), (13, 3), 1),
}
SIZES = [24, 32, 48, 64]


def build_cursors(a, outdir):
    name = "Ambiance-" + a["id"].capitalize()
    d = os.path.join(outdir, name)
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(os.path.join(d, "cursors"))
    open(os.path.join(d, "index.theme"), "w").write(f"[Icon Theme]\nName=Ambiance {a['name']}\nComment=Curseurs de l'ambiance {a['name']} (kde-ambiances)\nInherits=breeze_cursors\n")
    open(os.path.join(d, "cursor.theme"), "w").write(f"[Icon Theme]\nInherits={name}\n")
    with tempfile.TemporaryDirectory() as tmp:
        for cname, (aliases, fn, hot, nframes) in CURSORS.items():
            fbs = {}
            for size in SIZES:
                k = size / 32
                frames = []
                for i in range(nframes):
                    (w, h), px = render(fn(a["cursor"], i), size, tmp)
                    frames.append((w, h, round(hot[0] * k), round(hot[1] * k), 60 if nframes > 1 else 0, px))
                fbs[size] = frames
            open(os.path.join(d, "cursors", cname), "wb").write(xcursor(fbs))
            for al in aliases:
                os.symlink(cname, os.path.join(d, "cursors", al))
    return name


# ---------------------------------------------------------------- main
def main():
    T = os.path.join(ROOT, "themes")
    for sub in ["color-schemes", "desktoptheme", "konsole", "cursors"]:
        shutil.rmtree(os.path.join(T, sub), ignore_errors=True)
        os.makedirs(os.path.join(T, sub))
    for a in AMB:
        cap = a["id"].capitalize()
        cf = colors_file(a)
        open(os.path.join(T, "color-schemes", f"Ambiance{cap}.colors"), "w").write(cf)
        dt = os.path.join(T, "desktoptheme", "ambiance-" + a["id"])
        os.makedirs(dt)
        open(os.path.join(dt, "colors"), "w").write(cf)
        json.dump({"KPlugin": {"Id": "ambiance-" + a["id"], "Name": "Ambiance " + a["name"], "Description": "Style Plasma de l'ambiance " + a["name"],
                               "Authors": [{"Name": "Framana"}], "License": "MIT", "Version": "1.0", "Website": "https://github.com/Fram-sudo/kde-ambiances"},
                   "X-Plasma-API": "5.0"}, open(os.path.join(dt, "metadata.json"), "w"), ensure_ascii=False, indent=2)
        open(os.path.join(dt, "plasmarc"), "w").write("[ContrastEffect]\nenabled=true\nintensity=0.45\ncontrast=0.2\nsaturation=1.7\n\n[AdaptiveTransparency]\nenabled=true\n")
        open(os.path.join(T, "konsole", f"Ambiance{cap}.colorscheme"), "w").write(konsole(a))
        build_cursors(a, os.path.join(T, "cursors"))
        print("ok", a["id"])
    os.makedirs(os.path.join(ROOT, "shared"), exist_ok=True)
    js = ".pragma library\n// Généré par tools/build.py depuis ambiances/ambiances.json. Ne pas modifier à la main.\n"
    js += "var defaultId = " + json.dumps(DATA["default"]) + ";\n"
    js += "var list = " + json.dumps(AMB, ensure_ascii=False, indent=1) + ";\n"
    js += "function byId(id) { for (var i = 0; i < list.length; i++) if (list[i].id === id) return list[i]; return list[0]; }\n"
    js += "function indexOf(id) { for (var i = 0; i < list.length; i++) if (list[i].id === id) return i; return 0; }\n"
    open(os.path.join(ROOT, "shared", "Ambiances.js"), "w").write(js)
    # chaque paquet Plasma reçoit sa copie des fichiers partagés (ils doivent être autonomes)
    for dst, files in [("wallpaper/com.framana.ambiances.wallpaper/contents/ui", ["Ambiances.js", "Backdrop.qml", "Motif.qml", "SoftBlob.qml"]),
                       ("lockscreen/com.framana.ambiances/contents/lockscreen", ["Ambiances.js", "Backdrop.qml", "Motif.qml", "SoftBlob.qml"]),
                       ("plasmoid/com.framana.controlcentre/contents/ui", ["Ambiances.js"])]:
        for f in files:
            shutil.copy(os.path.join(ROOT, "shared", f), os.path.join(ROOT, dst, f))


if __name__ == "__main__":
    main()
