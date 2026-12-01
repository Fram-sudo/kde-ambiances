// Visualiseur : des barres qui bougent quand un lecteur joue (MPRIS).
import QtQuick
import org.kde.plasma.private.mpris as Mpris
Item {
    id: r
    property var cc; property var tile
    Mpris.Mpris2Model { id: mpris }
    readonly property bool playing: !!mpris.currentPlayer && mpris.currentPlayer.playbackStatus === Mpris.PlaybackStatus.Playing
    property int tick: 0
    Timer { interval: 120; repeat: true; running: r.playing && r.cc.expanded; onTriggered: r.tick++ }
    Row {
        anchors.fill: parent; spacing: 3
        Repeater {
            model: Math.max(8, Math.floor(r.width / 10))
            delegate: Rectangle {
                required property int index
                width: (r.width - (Math.max(8, Math.floor(r.width / 10)) - 1) * 3) / Math.max(8, Math.floor(r.width / 10))
                anchors.bottom: parent.bottom
                radius: 2; color: r.cc.t.acc
                opacity: 0.35 + 0.65 * (height / r.height)
                height: r.playing ? Math.max(4, (r.tick, Math.random()) * r.height * (0.45 + 0.55 * Math.sin(Math.PI * (index + 0.5) / Math.max(8, Math.floor(r.width / 10))))) : 4
                Behavior on height { NumberAnimation { duration: 120 } }
            }
        }
    }
}
