// Curseur épais : la couleur remplit la barre, l'icône et la valeur sont dedans. Couché ou debout.
import QtQuick
import ".."

Rectangle {
    id: s
    property var cc
    property string icon: "vol"
    property real value: 50
    property real from: 0
    property real to: 100
    property real step: 5
    property bool vertical: false
    property string suffix: vertical ? "" : " %"
    property string label: !cc ? "" : icon === "vol" ? "Volume" : icon === "volx" ? cc.tr("Volume, son coupé", "Volume, muted") : icon === "sun" ? cc.tr("Luminosité", "Brightness") : ""
    property string tip: label ? label + (cc.fr ? " : " : ": ") + Math.round(shown) + " %" : ""
    property string tipSub: cc ? (icon === "vol" || icon === "volx" ? cc.tr("Glisse, ou tourne la molette. Clic sur l'icône : couper", "Drag, or scroll. Click the icon: mute") : cc.tr("Glisse, ou tourne la molette", "Drag, or scroll")) : ""
    signal moved(real v)
    signal iconClicked()
    implicitHeight: 44
    radius: cc.t.radiusTile; color: cc.t.surf; clip: true
    property real live: NaN          // valeur qu'on vient de choisir, le temps que le système la confirme
    readonly property real shown: isNaN(live) ? value : live
    Timer { id: settle; interval: 600; onTriggered: s.live = NaN }
    function set(v) { v = Math.max(from, Math.min(to, Math.round(v))); live = v; settle.restart(); moved(v) }
    readonly property real pos: Math.max(0, Math.min(1, (shown - from) / Math.max(1, to - from)))
    readonly property real room: vertical ? height : width
    Relief { cc: s.cc; sunk: true }
    Rectangle {
        Relief { cc: s.cc; tone: "accent" }
        color: s.cc.t.acc; radius: s.radius
        width: s.vertical ? parent.width : Math.max(s.pos > 0 ? s.radius * 1.4 : 0, parent.width * s.pos); height: s.vertical ? Math.max(s.pos > 0 ? s.radius * 1.4 : 0, parent.height * s.pos) : parent.height
        anchors.bottom: parent.bottom
    }
    Icon { id: ic; name: s.icon; size: 19; color: s.pos * s.room > (s.vertical ? 28 : 26) ? s.cc.t.af : s.cc.t.tx
        x: s.vertical ? (parent.width - size) / 2 : 14; y: s.vertical ? parent.height - size - 16 : (parent.height - size) / 2 }
    Text {
        id: val
        text: Math.round(s.shown) + s.suffix; font.family: s.cc.t.fontBody; font.pixelSize: 14; font.weight: Font.Bold; font.features: ({ "tnum": 1 })
        readonly property bool tight: !s.vertical && s.pos * s.width > s.width - implicitWidth - 22     // la couleur arrive sur le chiffre : il passe à gauche
        x: s.vertical ? (parent.width - width) / 2 : tight ? 44 : parent.width - width - 14
        y: s.vertical ? 14 : (parent.height - height) / 2
        color: (s.vertical ? s.pos > 0.9 : tight) ? s.cc.t.af : s.cc.t.tx
    }
    property real wheelAcc: 0
    MouseArea {
        anchors.fill: parent; hoverEnabled: true; preventStealing: true; cursorShape: Qt.PointingHandCursor
        property bool onIcon: false
        function upd(m) { s.set(s.from + (s.vertical ? 1 - m.y / height : m.x / width) * (s.to - s.from)) }
        function hit(m) { return s.vertical ? m.y > height - 44 : m.x < 40 }
        onPressed: (m) => { onIcon = hit(m) && s.pos > 0.12; if (!onIcon) upd(m) }
        onPositionChanged: (m) => { if (pressed) { if (onIcon && hit(m)) return; onIcon = false; upd(m) } }
        onReleased: (m) => { if (onIcon) s.iconClicked() }
        onWheel: (w) => {
            s.wheelAcc += w.angleDelta.y
            if (Math.abs(s.wheelAcc) < 120) return
            const up = s.wheelAcc > 0, c = Math.round(s.shown); s.wheelAcc = 0
            s.set(up ? (Math.floor(c / s.step) + 1) * s.step : (Math.ceil(c / s.step) - 1) * s.step)
        }
    }
}
