// Infobulle aux couleurs de l'ambiance, comme sur la maquette : apparaît après 0,6 s,
// et tout de suite si on passe d'un bouton à son voisin (0,35 s de grâce).
import QtQuick
import Quickshell
import ".."

PopupWindow {
    id: tip
    property Item target: null
    property string text: ""
    property bool below: true
    property bool warm: false
    property bool mute: false
    onMuteChanged: if (mute) { delay.stop(); visible = false }
    color: "transparent"
    implicitWidth: box.width + 12
    implicitHeight: box.height + 12
    anchor.item: target
    anchor.edges: below ? Edges.Bottom : Edges.Top
    anchor.gravity: below ? Edges.Bottom : Edges.Top
    property int gap: 0                   // écart en plus sous le bouton (une marge négative éloigne la bulle)
    anchor.margins.bottom: below ? -gap : 0
    visible: false

    function show(item, t, isBelow) {
        if (!t || mute) return
        pendingItem = item; pendingText = t; below = isBelow !== false
        if (warm || visible) { apply(); } else delay.restart()
        cool.stop()
    }
    function hide(item) {
        if (pendingItem !== item && target !== item) return
        delay.stop()
        if (visible) { visible = false; warm = true; cool.restart() }
        pendingItem = null
    }
    property Item pendingItem: null
    property string pendingText: ""
    function apply() { target = pendingItem; text = pendingText; if (target) { visible = true; pop.restart() } }
    Timer { id: delay; interval: 600; onTriggered: tip.apply() }
    Timer { id: cool; interval: 350; onTriggered: tip.warm = false }

    Glass {
        id: box
        x: 6; y: 6
        width: lbl.implicitWidth + 20
        height: lbl.implicitHeight + 13
        radius: 11
        color: Theme.solid
        opacity: 0; scale: 0.92
        transformOrigin: tip.below ? Item.Top : Item.Bottom
        Text {
            id: lbl
            anchors.centerIn: parent
            text: tip.text
            color: Theme.t.tx
            font.family: Theme.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold
        }
    }
    ParallelAnimation { id: pop
        NumberAnimation { target: box; property: "opacity"; from: 0; to: 1; duration: Motion.fast }
        NumberAnimation { target: box; property: "scale"; from: 0.92; to: 1; duration: Motion.fast; easing.type: Easing.OutCubic } }
}
