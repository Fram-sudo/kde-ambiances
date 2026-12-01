// Halo : une tache de lumière qui bat et un horizon de barres en bas de l'écran.
// Il s'anime quand un lecteur (Spotify, Firefox, YouTube...) joue, via MPRIS.
import QtQuick

Item {
    id: h
    property var t
    property bool playing: probe.item ? probe.item.playing : false
    property real beat: 0

    Loader { id: probe; source: "MprisProbe.qml" }   // isolé : si le module MPRIS manque, le halo reste calme

    Timer {
        interval: 120; running: h.visible && h.playing; repeat: true
        onTriggered: { h.beat = 0.55 + Math.random() * 0.45; bars.tick++ }
    }
    Behavior on beat { NumberAnimation { duration: 110; easing.type: Easing.OutQuad } }
    onPlayingChanged: if (!playing) beat = 0

    SoftBlob {
        cx: h.width / 2; cy: h.height * 0.56
        rx: (190 + 60 * h.beat) * Math.max(h.width / 1440, 0.5); ry: rx
        core: 0.1
        color: Qt.rgba(Qt.color(h.t.acc).r, Qt.color(h.t.acc).g, Qt.color(h.t.acc).b, 0.10 + 0.12 * h.beat)
        Behavior on rx { NumberAnimation { duration: 140 } }
    }

    Row {
        id: bars
        property int tick: 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        height: 120
        spacing: 3
        opacity: 0.22
        Repeater {
            model: 72
            delegate: Rectangle {
                required property int index
                anchors.bottom: parent.bottom
                width: (bars.width - 71 * 3) / 72
                radius: 2
                color: h.t.acc
                height: h.playing ? 8 + (bars.tick, Math.random()) * 100 * (0.4 + 0.6 * Math.sin(Math.PI * index / 72)) : 4
                Behavior on height { NumberAnimation { duration: 130; easing.type: Easing.OutQuad } }
            }
        }
    }
}
