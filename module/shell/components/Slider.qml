// Curseur aux couleurs de l'ambiance (piste, remplissage, poignée).
import QtQuick
import ".."

Item {
    id: s
    property var cc
    property real value: 50
    property real from: 0
    property real to: 100
    property real step: 5
    property string label: ""
    property string tip: label ? label + (cc.fr ? " : " : ": ") + Math.round(shown) + " %" : ""
    property string tipSub: cc ? cc.tr("Glisse, ou tourne la molette", "Drag, or scroll") : ""
    signal moved(real v)
    implicitHeight: 18
    // valeur affichée : celle qu'on vient de choisir, le temps que le système la confirme
    // (on ne touche pas à « value » : il reste lié au vrai volume, à la vraie luminosité...)
    property real live: NaN
    readonly property real shown: isNaN(live) ? value : live
    Timer { id: settle; interval: 600; onTriggered: s.live = NaN }
    function set(v) { v = Math.max(s.from, Math.min(s.to, v)); s.live = v; settle.restart(); s.moved(v) }
    readonly property real pos: (shown - from) / Math.max(1, to - from)
    property real wheelAcc: 0
    Rectangle { id: track; anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 6; radius: 3; color: s.cc.t.track; Relief { cc: s.cc; sunk: true } }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: Math.max(6, s.pos * parent.width); height: 6; radius: 3; color: s.cc.t.acc }
    Rectangle {
        Relief { cc: s.cc; tone: "accent" }
        x: s.pos * (parent.width - width); anchors.verticalCenter: parent.verticalCenter
        width: 16; height: 16; radius: 8; color: s.cc.t.acc
        border.width: 3; border.color: s.cc.t.surf
        scale: ma.containsMouse || ma.pressed ? 1.2 : 1
        Behavior on scale { NumberAnimation { duration: Motion.fast } }
    }
    MouseArea {
        id: ma
        anchors.fill: parent; anchors.margins: -6
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        function upd(mx) { s.set(s.from + Math.max(0, Math.min(1, (mx - 6) / Math.max(1, s.width))) * (s.to - s.from)) }
        onPressed: (m) => upd(m.x)
        onPositionChanged: (m) => { if (pressed) upd(m.x) }
        // molette : par tranches de 5, calées sur les multiples de 5 (34 → 35 → 40...). Une encoche = un cran.
        onWheel: (w) => {
            s.wheelAcc += w.angleDelta.y
            if (Math.abs(s.wheelAcc) < 120 && Math.abs(w.angleDelta.y) >= 120) s.wheelAcc = w.angleDelta.y
            if (Math.abs(s.wheelAcc) < 120) return
            const up = s.wheelAcc > 0; s.wheelAcc = 0
            const cur = Math.round(s.shown)
            s.set(up ? (Math.floor(cur / s.step) + 1) * s.step : (Math.ceil(cur / s.step) - 1) * s.step)
        }
    }
}
