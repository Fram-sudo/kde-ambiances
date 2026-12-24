#!/usr/bin/env python3
"""Génère les thèmes globaux (look-and-feel) : defaults, écran de démarrage, aperçus."""
import json, os, sys, shutil
from PIL import Image, ImageDraw, ImageFont
SRC = sys.argv[1]; OUT = sys.argv[2]
data = json.load(open(SRC))["ambiances"]
N = {"sakura":"Sakura","foret":"Foret","neon":"Neon","encre":"Encre","lofi":"Lofi","golden":"Golden","course":"Course","abysses":"Abysses","aurore":"Aurore","kiku":"Kiku","hanabi":"Hanabi","chocolat":"Chocolat"}
def rgb(h): h=h.lstrip('#'); h=h[-6:]; return tuple(int(h[i:i+2],16) for i in (0,2,4))
def dark(h): r,g,b=rgb(h); return (0.299*r+0.587*g+0.114*b) < 128
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
def emblem(i, col, bg):
    """L'emblème de l'ambiance en image intégrée (mêmes dessins que module/shell/Emblems.js)."""
    import subprocess
    js = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../module/shell/Emblems.js")).read().replace(".pragma library", "")
    return subprocess.run(["node", "-e", js + f";process.stdout.write(svg({json.dumps(i)},{json.dumps(col)},{json.dumps(bg)}))"], capture_output=True, text=True, check=True).stdout
def light(h, k=.88): r = rgb(h); return "#%02x%02x%02x" % tuple(round(c * k + 255 * (1 - k)) for c in r)
def splash_qml(a):
    """Écran de chargement de KDE : le fond flou, l'emblème et « Bonsoir <prénom> » lettre par lettre.
    Le prénom (__PRENOM__) est posé par installer.sh. La coque reprend exactement la même image
    (module/shell/components/SplashStage.qml), sans coupure."""
    at = a["acc"] if a.get("light") else light(a["acc"])
    return ("""import QtQuick

// Écran de chargement de KDE (généré par tools/gen_lnf.py). Même dessin que l'accueil de la coque : quand
// KDE le ferme, la coque affiche la même image, puis le bureau s'ouvre.
Rectangle {
    id: root
    color: "@BG@"
    property int stage
    readonly property string name: "__PRENOM__"
    readonly property int hour: new Date().getHours()
    readonly property bool fr: Qt.locale().name.indexOf("fr") === 0
    readonly property string hello: (hour >= 18 || hour < 5 ? (fr ? "Bonsoir" : "Good evening") : (fr ? "Bonjour" : "Hello")) + (name && name.indexOf("__") < 0 ? " " + name : "")
    Image { anchors.fill: parent; anchors.margins: -20; fillMode: Image.PreserveAspectCrop; smooth: true; opacity: 0.22; source: "fond.jpg" }
    Image {
        id: em
        width: 130; height: 130; sourceSize.width: 260; sourceSize.height: 260; smooth: true; mipmap: true
        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 - 138
        source: "@EMB@"
        ParallelAnimation { running: true
            NumberAnimation { target: em; property: "scale"; from: 0.3; to: 1; duration: 1500; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            NumberAnimation { target: em; property: "rotation"; from: -140; to: 0; duration: 1500; easing.type: Easing.OutCubic }
            NumberAnimation { target: em; property: "opacity"; from: 0; to: 1; duration: 500 } }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 + 18
        Repeater {
            model: root.hello.length
            delegate: Text {
                id: ch
                required property int index
                text: root.hello.charAt(index); color: "@TX@"; font.family: "@FONT@"; font.pixelSize: 64; font.weight: Font.DemiBold; renderType: Text.NativeRendering
                opacity: 0
                transform: Translate { id: rise; y: 16 }
                SequentialAnimation { running: true
                    PauseAnimation { duration: 250 + ch.index * 55 }
                    ParallelAnimation {
                        NumberAnimation { target: ch; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutQuad }
                        NumberAnimation { target: rise; property: "y"; to: 0; duration: 550; easing.type: Easing.OutCubic } } }
            }
        }
    }
    // la barre suit les étapes du chargement de KDE (1 à 6)
    Rectangle { width: 260; height: 5; radius: 2.5; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 + 124; color: "@TRACK@"
        Rectangle { height: 5; radius: 2.5; color: "@ACC@"; width: parent.width * Math.max(0.06, Math.min(1, root.stage / 6)); Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } } } }
}
""".replace("@BG@", a["bg"]).replace("@TX@", a["tx"]).replace("@ACC@", a["acc"]).replace("@FONT@", a.get("fontDisplay", "sans-serif"))
       .replace("@TRACK@", "#%02x%s" % (36 if a.get("light") else 43, a["tx"].lstrip("#")[-6:])).replace("@EMB@", emblem(a["id"], at, a["bg"])))

font = ImageFont.load_default(size=40) if hasattr(ImageFont,"load_default") else None
shutil.rmtree(OUT, ignore_errors=True)
for a in data:
    i, n = a["id"], N[a["id"]]; pid = f"com.framana.ambiances.{i}"
    d = os.path.join(OUT, pid, "contents"); os.makedirs(d+"/splash", exist_ok=True); os.makedirs(d+"/previews", exist_ok=True)
    json.dump({"KPlugin":{"Id":pid,"Name":f"Ambiance {a['name']}","Description":f"Thème global Ambiances : {a['name']}",
        "Authors":[{"Name":"Framana"}],"License":"MIT","Version":"4.0","Website":"https://github.com/Fram-sudo/kde-ambiances"},
        "KPackageStructure":"Plasma/LookAndFeel","X-Plasma-APIVersion":"2"},
        open(os.path.join(OUT,pid,"metadata.json"),"w"), indent=2, ensure_ascii=False)
    icons = "breeze-dark" if dark(a["bg"]) else "breeze"
    open(d+"/defaults","w").write(f"""[kdeglobals][General]
ColorScheme=Ambiance{n}

[kdeglobals][KDE]
widgetStyle=Breeze

[kdeglobals][Icons]
Theme={icons}

[plasmarc][Theme]
name=ambiance-{i}

[kcminputrc][Mouse]
cursorTheme=Ambiance-{n}

[kwinrc][org.kde.kdecoration2]
library=org.kde.breeze
theme=Breeze

[KSplash]
Theme={pid}
""")
    open(d+"/splash/Splash.qml","w").write(splash_qml(a))
    from PIL import ImageFilter
    img = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../images", f"ambiance-{i}.jpg")
    Image.open(img).convert("RGB").resize((640, 360), Image.LANCZOS).filter(ImageFilter.GaussianBlur(6)).save(d+"/splash/fond.jpg", quality=88)

    for fname, size in (("preview.png",(400,250)),("fullscreenpreview.jpg",(1920,1080))):
        im = Image.new("RGB", size, rgb(a["bg"])); dr = ImageDraw.Draw(im); w,h = size; k = w/400
        dr.rounded_rectangle([w*.08,h*.06,w*.92,h*.06+18*k], radius=9*k, fill=tuple(int(c*.85+ (255 if not dark(a['bg']) else 40)*.15) for c in rgb(a["bg"])))
        dr.ellipse([w*.5-60*k,h*.45-60*k,w*.5+60*k,h*.45+60*k], fill=rgb(a["acc"]))
        dr.rounded_rectangle([w*.3,h*.86,w*.7,h*.86+22*k], radius=11*k, fill=tuple(min(255,int(c*.7+80*.3)) for c in rgb(a["tx"])) if dark(a['bg']) else tuple(int(c*.9) for c in rgb(a["bg"])))
        try: dr.text((w*.5,h*.72), a["name"], fill=rgb(a["tx"]), anchor="mm", font=ImageFont.load_default(size=int(26*k)))
        except Exception: pass
        im.save(d+"/previews/"+fname, quality=88)
print("ok", len(data))
