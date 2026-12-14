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
    property real centerY: 0        // milieu de l'heure et de la date (donné par main.qml) : la lueur se pose dessous
    opacity: playing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 600 } }

    Loader { id: probe; source: "MprisProbe.qml" }   // isolé : si le module MPRIS manque, le halo reste calme
    property bool paused: false     // fond caché (fenêtre agrandie, plein écran...) : on n'écoute plus le son
    AudioLevels { id: audio; enabled: h.visible && !h.paused }

    // sans le son en direct : battement doux, comme la maquette
    Timer {
        interval: 550; running: h.visible && h.playing && !h.live; repeat: true; triggeredOnStart: true
        onTriggered: { h.beat = h.beat > 0.5 ? 0.15 : 0.9; bars.tick++ }
    }
    Binding { target: h; property: "beat"; value: Math.min(1, audio.bass * 1.6); when: h.live; restoreMode: Binding.RestoreNone }
    Behavior on beat { NumberAnimation { duration: h.live ? 90 : 520; easing.type: Easing.InOutSine } }

    SoftBlob {
        cx: h.width / 2; cy: h.centerY > 0 ? h.centerY : 250 * h.k
        rx: (260 + 40 * h.beat) * h.k; ry: (150 + 25 * h.beat) * h.k
        core: 0.1
        color: Qt.rgba(Qt.color(h.t.acc).r, Qt.color(h.t.acc).g, Qt.color(h.t.acc).b, 0.16 + 0.14 * h.beat)
    }

    // couleur des barres : bien lisible sur la scène de l'ambiance. Accent sur les scènes claires ;
    // sur les scènes sombres (ou la nuit de Chocolat) une teinte claire de l'accent.
    readonly property color barColor: {
        const a = Qt.color(h.t.acc)
        if (h.t.clockMu) return h.t.clockMu
        if (h.t.light) return a
        return Qt.rgba(a.r + (1 - a.r) * 0.3, a.g + (1 - a.g) * 0.3, a.b + (1 - a.b) * 0.3, 1)
    }

    // une seule horloge pour toutes les barres, calée sur l'affichage de l'écran : chaque barre glisse
    // vers sa valeur à chaque image (montée rapide, descente plus douce). Rien ne saute, quel que
    // soit le rythme d'arrivée des niveaux du son.
    FrameAnimation { id: frames; running: h.visible && h.opacity > 0 && !h.paused }

    Item {
        id: bars
        property int tick: 0
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 120 * h.k
        opacity: 0.3    // discret : un plus sur le bureau, pas un premier plan
        Row {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            spacing: 6
            Repeater {
                model: 48
                delegate: Item {
                    id: bar
                    required property int index
                    readonly property real shape: 0.35 + 0.65 * Math.sin(Math.PI * (index + 0.5) / 48)
                    readonly property real target: h.live ? Math.min(1, audio.levels[index] || 0) : (bars.tick, Math.random()) * shape * 0.8
                    property real cur: 0
                    Connections {
                        target: frames
                        function onTriggered() {
                            const dt = Math.min(0.05, frames.frameTime)
                            const rate = bar.target > bar.cur ? (h.live ? 28 : 6) : (h.live ? 9 : 4)
                            bar.cur += (bar.target - bar.cur) * (1 - Math.exp(-rate * dt))
                        }
                    }
                    readonly property real hgt: bar.cur * 112 * h.k
                    anchors.bottom: parent.bottom
                    width: (bars.width - 12 - 47 * 6) / 48
                    height: bars.height
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width; height: bar.hgt
                        radius: Math.min(3, height / 2)   // bout à peine arrondi
                        opacity: Math.min(1, bar.cur * 12)
                        gradient: Gradient {
                            GradientStop { position: 0; color: Qt.rgba(h.barColor.r, h.barColor.g, h.barColor.b, 0.35) }
                            GradientStop { position: 0.6; color: h.barColor }
                        }
                    }
                }
            }
        }
    }
}
