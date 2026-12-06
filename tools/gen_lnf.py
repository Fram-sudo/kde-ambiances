#!/usr/bin/env python3
"""Génère les thèmes globaux (look-and-feel) : defaults, écran de démarrage, aperçus."""
import json, os, sys, shutil
from PIL import Image, ImageDraw, ImageFont
SRC = sys.argv[1]; OUT = sys.argv[2]
data = json.load(open(SRC))["ambiances"]
N = {"sakura":"Sakura","foret":"Foret","neon":"Neon","encre":"Encre","lofi":"Lofi","golden":"Golden","course":"Course","abysses":"Abysses","aurore":"Aurore","kiku":"Kiku","hanabi":"Hanabi","chocolat":"Chocolat"}
def rgb(h): h=h.lstrip('#'); h=h[-6:]; return tuple(int(h[i:i+2],16) for i in (0,2,4))
def dark(h): r,g,b=rgb(h); return (0.299*r+0.587*g+0.114*b) < 128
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
    open(d+"/splash/Splash.qml","w").write(f"""import QtQuick

Rectangle {{
    id: root
    color: "{a['bg']}"
    property int stage

    Column {{
        anchors.centerIn: parent
        spacing: 26
        Text {{
            anchors.horizontalCenter: parent.horizontalCenter
            text: "{a['name']}"
            color: "{a['tx']}"
            font.family: "{a['fontDisplay']}"
            font.pixelSize: 44
            font.weight: Font.DemiBold
            opacity: root.stage > 0 ? 1 : 0
            Behavior on opacity {{ NumberAnimation {{ duration: 500 }} }}
        }}
        Rectangle {{
            anchors.horizontalCenter: parent.horizontalCenter
            width: 220; height: 4; radius: 2
            color: Qt.rgba({rgb(a['acc'])[0]/255:.3f}, {rgb(a['acc'])[1]/255:.3f}, {rgb(a['acc'])[2]/255:.3f}, 0.18)
            Rectangle {{
                height: parent.height; radius: 2
                color: "{a['acc']}"
                width: parent.width * Math.min(root.stage, 6) / 6
                Behavior on width {{ NumberAnimation {{ duration: 400; easing.type: Easing.OutCubic }} }}
            }}
        }}
    }}
}}
""")
    for fname, size in (("preview.png",(400,250)),("fullscreenpreview.jpg",(1920,1080))):
        im = Image.new("RGB", size, rgb(a["bg"])); dr = ImageDraw.Draw(im); w,h = size; k = w/400
        dr.rounded_rectangle([w*.08,h*.06,w*.92,h*.06+18*k], radius=9*k, fill=tuple(int(c*.85+ (255 if not dark(a['bg']) else 40)*.15) for c in rgb(a["bg"])))
        dr.ellipse([w*.5-60*k,h*.45-60*k,w*.5+60*k,h*.45+60*k], fill=rgb(a["acc"]))
        dr.rounded_rectangle([w*.3,h*.86,w*.7,h*.86+22*k], radius=11*k, fill=tuple(min(255,int(c*.7+80*.3)) for c in rgb(a["tx"])) if dark(a['bg']) else tuple(int(c*.9) for c in rgb(a["bg"])))
        try: dr.text((w*.5,h*.72), a["name"], fill=rgb(a["tx"]), anchor="mm", font=ImageFont.load_default(size=int(26*k)))
        except Exception: pass
        im.save(d+"/previews/"+fname, quality=88)
print("ok", len(data))
