// Indice de défilement : quand une zone a plus de contenu qu'elle n'en montre, un léger fondu
// apparaît sur le bord où il reste quelque chose, avec un petit chevron, et une fine barre se
// montre au survol ou pendant le défilement. Rien du tout si tout tient dans la zone.
// Usage : ScrollHint { target: maListe; color: <couleur du fond sous la liste>; accent: ... }
import QtQuick
import ".."

Item {
    id: h
    property Flickable target
    property color color: "black"
    property color accent: "white"
    property real fade: 26
    property real barOut: 0          // décale la barre vers l'extérieur
    x: target ? target.x : 0; y: target ? target.y : 0
    width: target ? target.width : 0; height: target ? target.height : 0
    z: (target ? target.z : 0) + 5

    readonly property bool more: !!target && target.contentHeight > target.height + 2
    readonly property bool up: more && target.contentY > 2
    readonly property bool down: more && target.contentY + target.height < target.contentHeight - 2
    readonly property color clear: Qt.rgba(h.color.r, h.color.g, h.color.b, 0)

    Rectangle {
        width: parent.width; height: h.fade
        opacity: h.up ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
        gradient: Gradient { GradientStop { position: 0; color: h.color } GradientStop { position: 1; color: h.clear } }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width; height: h.fade
        opacity: h.down ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
        gradient: Gradient { GradientStop { position: 0; color: h.clear } GradientStop { position: 1; color: h.color } }
    }
    // petit chevron en bas (ou en haut une fois arrivé tout en bas)
    Icon {
        name: "right"
        size: 14; stroke: 2.4
        color: h.accent
        anchors.horizontalCenter: parent.horizontalCenter
        y: h.down ? parent.height - 16 : 2
        rotation: h.down ? 90 : -90
        opacity: h.more && !h.target.moving && (h.down || h.up) ? 0.75 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
    }
    // barre : visible au survol et pendant le défilement
    HoverHandler { id: hov; parent: h.target || h }      // sur la zone elle-même : posé par-dessus, il privait tout le reste du survol
    Rectangle {
        visible: h.more
        x: parent.width - 4 + h.barOut; width: 3; radius: 1.5
        color: h.accent
        readonly property real ratio: h.target ? Math.min(1, h.target.height / Math.max(1, h.target.contentHeight)) : 1
        height: Math.max(18, parent.height * ratio)
        y: h.target ? (parent.height - height) * Math.max(0, Math.min(1, h.target.contentY / Math.max(1, h.target.contentHeight - h.target.height))) : 0
        opacity: h.target && (h.target.moving || hov.hovered) ? 0.55 : 0.18
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
    }
}
