// Halo : une tache de lumière qui bat et un horizon de barres en bas de l'écran, au-dessus de la scène animée.
// Les barres suivent vraiment le son (ambiance-audio + cava). Visible seulement quand un lecteur
// joue (MPRIS), comme sur la maquette. Sans cava, il reste une animation douce.
import QtQuick

Item {
    id: h
    property var t
    property real k: 1
    readonly property bool mprisPlaying: probe.item ? probe.item.playing : false
    // le son réel compte aussi : certains lecteurs (onglets du navigateur) annoncent mal leur état
    property bool soundOn: false
    readonly property bool playing: mprisPlaying || soundOn
    Timer { id: soundHold; interval: 2500; onTriggered: h.soundOn = false }
    Connections { target: audio; function onLevelChanged() { if (audio.level > 0.06) { h.soundOn = true; soundHold.restart() } } }
    readonly property bool live: audio.live && audio.levels.length > 0
    property real beat: 0
    opacity: playing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 600 } }

    Loader { id: probe; source: "MprisProbe.qml" }   // isolé : si le module MPRIS manque, le halo reste calme
    AudioLevels { id: audio; enabled: h.visible }

    // sans le son en direct : battement doux, comme la maquette
    Timer {
        interval: 550; running: h.visible && h.playing && !h.live; repeat: true; triggeredOnStart: true
        onTriggered: { h.beat = h.beat > 0.5 ? 0.15 : 0.9; bars.tick++ }
    }
    Binding { target: h; property: "beat"; value: Math.min(1, audio.bass * 1.6); when: h.live; restoreMode: Binding.RestoreNone }
    Behavior on beat { NumberAnimation { duration: h.live ? 90 : 520; easing.type: Easing.InOutSine } }

    SoftBlob {
        cx: h.width / 2; cy: 40 * h.k + 210 * h.k
        rx: (260 + 40 * h.beat) * h.k; ry: (150 + 25 * h.beat) * h.k
        core: 0.1
        color: Qt.rgba(Qt.color(h.t.acc).r, Qt.color(h.t.acc).g, Qt.color(h.t.acc).b, 0.16 + 0.14 * h.beat)
    }

    Item {
        id: bars
        property int tick: 0
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 130 * h.k
        opacity: 0.42   // au-dessus des fonds animés : il doit se voir sur toutes les scènes
        Row {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            spacing: 6
            Repeater {
                model: 48
                delegate: Rectangle {
                    required property int index
                    readonly property real shape: 0.35 + 0.65 * Math.sin(Math.PI * (index + 0.5) / 48)
                    readonly property real v: h.live ? (audio.levels[index] || 0) : ((bars.tick, Math.random()) * shape)
                    anchors.bottom: parent.bottom
                    width: (bars.width - 12 - 47 * 6) / 48
                    radius: 6
                    color: h.t.acc
                    // rien du tout quand c'est silencieux (plus de petits traits qui traînent en bas de l'écran)
                    height: v < 0.02 ? 0 : v * 125 * h.k
                    visible: height > 1
                    Behavior on height { NumberAnimation { duration: h.live ? 70 : 500; easing.type: Easing.OutQuad } }
                    // fondu vers le haut, comme le masque de la maquette
                    gradient: Gradient {
                        GradientStop { position: 0; color: Qt.rgba(Qt.color(h.t.acc).r, Qt.color(h.t.acc).g, Qt.color(h.t.acc).b, 0.25) }
                        GradientStop { position: 0.7; color: h.t.acc }
                    }
                }
            }
        }
    }
}
