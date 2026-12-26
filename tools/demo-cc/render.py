#!/usr/bin/env python3
# Images du centre de contrôle, rendu par Qt hors écran (captures/*.webp + meta.json).
# Le QML de module/shell tourne hors écran avec PySide6, sur des modules Quickshell de remplacement
# (qs/) et des réponses toutes prêtes (replies.js). Une image par ambiance, langue et page, plus
# l'accueil avec la musique en pause. Voir README.md.
import os, re, sys, json, shutil, subprocess, argparse

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
PAGES = ["home", "agenda", "audio", "sys", "apps"]
ICON_DIRS = [os.environ.get("ICONS", ""), os.path.expanduser("~/.local/share/icons/Papirus/64x64/apps"), "/usr/share/icons/Papirus/64x64/apps", "/usr/share/icons/hicolor/scalable/apps"]


def prep(build):
    """Copie la coque et l'adapte au banc d'essai (sans Wayland ni KWin)."""
    shutil.rmtree(build, ignore_errors=True)
    os.makedirs(build + "/run")
    shutil.copytree(REPO + "/module/shell", build + "/shell")
    shutil.copytree(HERE + "/qs", build + "/qs")
    shutil.copy(HERE + "/replies.js", build + "/replies.js")
    for root, _, files in os.walk(build):
        for f in files:
            p = os.path.join(root, f)
            if not f.endswith((".qml", "qmldir")): continue
            s = open(p, encoding="utf-8").read().replace("@BUILD@", build).replace("@REPO@", REPO)
            if root.startswith(build + "/shell"):
                out = []
                for line in s.split("\n"):
                    if "WlrLayershell.layer:" in line: line = line.replace("WlrLayershell.layer:", "layer:")
                    elif "WlrLayershell." in line or "BackgroundEffect." in line: continue
                    out.append(line)
                s = "\n".join(out)
                if f == "Weather.qml":   # la météo passe par les réponses toutes prêtes
                    s = re.sub(r"function get\(url, cb\) \{.*\}\n", 'function get(url, cb) { Qt.callLater(() => { try { cb(JSON.parse(Stage.reply("http " + url))) } catch (e) {} }) }\n', s)
                    s = s.replace("import QtQuick\n", "import QtQuick\nimport Quickshell\n", 1)
                if f == "CCWindow.qml":   # fond transparent : seule la boîte du centre est capturée
                    s = s.replace("        visible: win.alive\n    }", "        visible: false\n    }", 1)
            open(p, "w", encoding="utf-8").write(s)
    for root, _, files in os.walk(build + "/shell"):
        qml = sorted(f for f in files if f.endswith(".qml") and f[0].isupper())
        if not qml: continue
        lines = []
        for f in qml:
            single = "pragma Singleton" in open(os.path.join(root, f), encoding="utf-8").read()
            lines.append(("singleton " if single else "") + f"{f[:-4]} 1.0 {f}")
        open(os.path.join(root, "qmldir"), "w").write("\n".join(lines) + "\n")
    s = open(HERE + "/scene.qml.in", encoding="utf-8").read().replace("@BUILD@", build).replace("@REPO@", REPO)
    open(build + "/shell/scene.qml", "w", encoding="utf-8").write(s)


def worker(build, out, amb):
    """Un processus par ambiance : capture toutes les pages, en français et en anglais."""
    from PySide6.QtGui import QGuiApplication, QImage, QPainter, QColor
    from PySide6.QtQuick import QQuickView, QQuickImageProvider
    from PySide6.QtQml import QQmlImageProviderBase
    from PySide6.QtSvg import QSvgRenderer
    from PySide6.QtCore import QUrl, QTimer, Qt, QMetaObject, Q_ARG
    from PIL import Image

    class Icons(QQuickImageProvider):
        def __init__(self): super().__init__(QQmlImageProviderBase.ImageType.Image)
        def requestImage(self, id, size, req):
            name = id.split("?")[0]; w = req.width() if req.width() > 0 else 64; h = req.height() if req.height() > 0 else w
            img = QImage(w, h, QImage.Format_ARGB32_Premultiplied); img.fill(Qt.transparent)
            for d in ICON_DIRS:
                p = os.path.join(d, name + ".svg")
                if os.path.exists(p): r = QSvgRenderer(p); pa = QPainter(img); r.render(pa); pa.end(); break
            return img

    app = QGuiApplication(sys.argv[:1])
    v = QQuickView(); v.setColor(QColor(0, 0, 0, 0)); v.engine().addImportPath(build + "/qs"); v.engine().addImageProvider("icon", Icons())
    v.setResizeMode(QQuickView.SizeRootObjectToView); v.resize(1920, 1080)
    v.setSource(QUrl.fromLocalFile(build + "/shell/scene.qml"))
    for e in v.errors(): print("ERR", e.toString())
    v.show(); root = v.rootObject()
    js = lambda c: QMetaObject.invokeMethod(root, "act", Q_ARG("QVariant", c))
    jobs = [(l, p, True) for l in ("fr", "en") for p in PAGES] + [(l, "home", False) for l in ("fr", "en")]
    meta, st = {}, {"i": -1}

    def nxt():
        st["i"] += 1
        if st["i"] >= len(jobs):
            json.dump(meta, open(f"{out}/.meta_{amb}.json", "w")); app.quit(); return
        l, p, playing = jobs[st["i"]]
        js(f"Stage.env = Object.assign({{}}, Stage.env, {{BARE: '1'}}); Theme.id = '{amb}'; Config.lang = '{l}'; ShellState.ccPage = '{p}'; ShellState.ccOpen = true; Media.player.isPlaying = {'true' if playing else 'false'}")
        QTimer.singleShot(1300 if st["i"] else 2500, lambda: grab(l, p, playing))

    def grab(l, p, playing):
        fn = f"{build}/_t.png"; v.grabWindow().save(fn)
        im = Image.open(fn); sc = im.size[0] / 1920
        bb = im.getchannel("A").point(lambda x: 255 if x > 3 else 0).getbbox()
        key = f"{amb}_{l}_{p}" + ("" if playing else "p")
        im.crop(bb).save(f"{out}/{key}.webp", "WEBP", quality=90, method=5)
        meta[key] = round((bb[3] - bb[1]) / sc, 2)
        if round(bb[0] / sc) != 452 or round(bb[1] / sc) != 62: print(f"attention : {key} n'est pas à (452, 62) mais à ({bb[0] / sc}, {bb[1] / sc})")
        nxt()

    QTimer.singleShot(500, nxt); app.exec()


def main():
    ap = argparse.ArgumentParser(description="Captures du centre de contrôle pour demo/")
    ap.add_argument("ambiances", nargs="*", help="ids (toutes par défaut)")
    ap.add_argument("--build", default="/tmp/demo-cc")
    ap.add_argument("--worker", help=argparse.SUPPRESS)
    a = ap.parse_args()
    out = os.environ.get("SORTIE", os.getcwd() + "/captures")
    if a.worker: worker(a.build, out, a.worker); return
    ids = a.ambiances or re.findall(r'^  "id": "([^"]+)"', open(REPO + "/module/shell/Ambiances.js", encoding="utf-8").read(), re.M)
    prep(a.build); os.makedirs(out, exist_ok=True)
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_SCALE_FACTOR="2")   # en 2x : net sur les écrans HiDPI
    for i in ids:
        print("…", i, flush=True)
        subprocess.run([sys.executable, __file__, "--build", a.build, "--worker", i], env=env, timeout=600)
    meta = json.load(open(out + "/meta.json")) if os.path.exists(out + "/meta.json") else {}
    for i in ids:
        p = f"{out}/.meta_{i}.json"
        if os.path.exists(p): meta.update(json.load(open(p))); os.remove(p)
    json.dump(dict(sorted(meta.items())), open(out + "/meta.json", "w"), separators=(",", ":"))
    print(len(meta), "captures")


if __name__ == "__main__":
    main()
