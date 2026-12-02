// Visualiseur : des barres qui suivent vraiment le son (ambiance-audio + cava).
// Sans cava, elles bougent doucement quand un lecteur joue (MPRIS).
import QtQuick
import "../.."
Item {
    id: r
    property var cc; property var tile
    property bool soundOn: false
    readonly property bool playing: Media.playing || soundOn
    AudioLevels { id: audio; enabled: r.cc.expanded }
    Timer { id: soundHold; interval: 2500; onTriggered: r.soundOn = false }
    Connections { target: audio; function onLevelChanged() { if (audio.level > 0.03) { r.soundOn = true; soundHold.restart() } } }
    readonly property bool live: audio.live && audio.levels.length > 0
    readonly property int n: Math.max(8, Math.floor(r.width / 10))
    property int tick: 0
    Timer { interval: 450; repeat: true; running: r.playing && r.cc.expanded && !r.live; onTriggered: r.tick++ }
    Row {
        anchors.fill: parent; spacing: 3
        Repeater {
            model: r.n
            delegate: Rectangle {
                required property int index
                readonly property real v: r.live ? (audio.levels[Math.floor(index * audio.levels.length / r.n)] || 0)
                                                 : ((r.tick, Math.random()) * (0.45 + 0.55 * Math.sin(Math.PI * (index + 0.5) / r.n)))
                width: (r.width - (r.n - 1) * 3) / r.n
                anchors.bottom: parent.bottom
                radius: 2; color: r.cc.t.acc
                opacity: 0.35 + 0.65 * (height / r.height)
                height: r.playing ? Math.max(4, v * r.height) : 4
                Behavior on height { NumberAnimation { duration: r.live ? 70 : 420; easing.type: Easing.OutQuad } }
            }
        }
    }
}
