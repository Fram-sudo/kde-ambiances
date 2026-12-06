#!/usr/bin/env python3
"""Génère les thèmes globaux (look-and-feel) : defaults, écran de démarrage, aperçus."""
import json, os, sys, shutil
from PIL import Image, ImageDraw, ImageFont
SRC = sys.argv[1]; OUT = sys.argv[2]
data = json.load(open(SRC))["ambiances"]
N = {"sakura":"Sakura","foret":"Foret","neon":"Neon","encre":"Encre","lofi":"Lofi","golden":"Golden","course":"Course","abysses":"Abysses","aurore":"Aurore","kiku":"Kiku","hanabi":"Hanabi","chocolat":"Chocolat"}
def rgb(h): h=h.lstrip('#'); h=h[-6:]; return tuple(int(h[i:i+2],16) for i in (0,2,4))
def dark(h): r,g,b=rgb(h); return (0.299*r+0.587*g+0.114*b) < 128
def splash_qml(a):
    """Écran de chargement de KDE : « Bonjour/Bonsoir <prénom> » s'écrit lettre par lettre sur la couleur
    de l'ambiance. Le prénom (__PRENOM__) est posé par installer.sh. La coque reprend exactement la même
    mise en page en fin de chargement, sans coupure (module/shell/Greeting.qml)."""
    return f"""import QtQuick

// Écran de chargement de KDE (généré par tools/gen_lnf.py). Même mise en page que l'accueil de la coque :
// quand KDE le ferme, la coque affiche le même texte au même endroit, puis fond vers le bureau.
Rectangle {{
    id: root
    color: "{a['bg']}"
    property int stage
    readonly property string name: "__PRENOM__"
    readonly property int hour: new Date().getHours()
    readonly property string hello: (hour >= 18 || hour < 5 ? "Bonsoir" : "Bonjour") + (name && name.indexOf("__") < 0 ? " " + name : "")
    Column {{
        anchors.centerIn: parent
        spacing: 18
        Row {{
            anchors.horizontalCenter: parent.horizontalCenter
            Repeater {{
                model: root.hello.length
                delegate: Text {{
                    id: ch
                    required property int index
                    text: root.hello.charAt(index)
                    color: "{a['tx']}"
                    font.family: "{a.get('fontDisplay', 'sans-serif')}"; font.pixelSize: 64; font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                    opacity: 0
                    transform: Translate {{ id: rise; y: 14 }}
                    SequentialAnimation {{
                        running: true
                        PauseAnimation {{ duration: 250 + ch.index * 70 }}
                        ParallelAnimation {{
                            NumberAnimation {{ target: ch; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutQuad }}
                            NumberAnimation {{ target: rise; property: "y"; to: 0; duration: 520; easing.type: Easing.OutCubic }}
                        }}
                    }}
                }}
            }}
        }}
        Rectangle {{
            anchors.horizontalCenter: parent.horizontalCenter
            width: 10; height: 10; radius: 5; color: "{a['acc']}"
            opacity: 0
            NumberAnimation on opacity {{ running: true; to: 1; duration: 500; easing.type: Easing.OutQuad }}
        }}
    }}
}}
"""

font = ImageFont.load_default(size=40) if hasattr(ImageFont,"load_default") else None
shutil.rmtree(OUT, ignore_errors=True)
for a in data:
    i, n = a["id"], N[a["id"]]; pid = f"com.framana.ambiances.{i}"
    d = os.path.join(OUT, pid, "contents"); os.makedirs(d+"/splash", exist_ok=True); os.makedirs(d+"/previews", exist_ok=True)
    json.dump({"KPlugin":{"Id":pid,"Name":f"Ambiance {a['name']}","Description":f"Thème global Ambiances : {a['name']}",
        "Authors":[{"Name":"Framana"}],"License":"MIT","Version":"3.0","Website":"https://github.com/Fram-sudo/kde-ambiances"},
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

    for fname, size in (("preview.png",(400,250)),("fullscreenpreview.jpg",(1920,1080))):
        im = Image.new("RGB", size, rgb(a["bg"])); dr = ImageDraw.Draw(im); w,h = size; k = w/400
        dr.rounded_rectangle([w*.08,h*.06,w*.92,h*.06+18*k], radius=9*k, fill=tuple(int(c*.85+ (255 if not dark(a['bg']) else 40)*.15) for c in rgb(a["bg"])))
        dr.ellipse([w*.5-60*k,h*.45-60*k,w*.5+60*k,h*.45+60*k], fill=rgb(a["acc"]))
        dr.rounded_rectangle([w*.3,h*.86,w*.7,h*.86+22*k], radius=11*k, fill=tuple(min(255,int(c*.7+80*.3)) for c in rgb(a["tx"])) if dark(a['bg']) else tuple(int(c*.9) for c in rgb(a["bg"])))
        try: dr.text((w*.5,h*.72), a["name"], fill=rgb(a["tx"]), anchor="mm", font=ImageFont.load_default(size=int(26*k)))
        except Exception: pass
        im.save(d+"/previews/"+fname, quality=88)
print("ok", len(data))
