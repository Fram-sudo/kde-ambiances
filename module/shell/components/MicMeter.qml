// Vu-mètre du micro : cava écoute seulement le micro choisi (pas la musique), et seulement quand
// le centre de contrôle est ouvert sur cette tuile.
import QtQuick
import Quickshell
import Quickshell.Io
Item {
    id: m
    clip: true
    property var cc
    property bool muted: false
    property bool active: false
    property string sourceName: ""
    property var hist: []
    property real level: 0
    Process {
        id: cava
        running: m.active && m.sourceName !== ""
        command: ["sh", "-c",
            'c="${XDG_RUNTIME_DIR:-/tmp}/ambiances-mic.conf"; printf "[general]\\nbars = 8\\nframerate = 25\\n[input]\\nmethod = pipewire\\nsource = %s\\n[output]\\nmethod = raw\\nraw_target = /dev/stdout\\ndata_format = ascii\\nascii_max_range = 1000\\nbar_delimiter = 59\\nframe_delimiter = 10\\n" "$1" > "$c"; exec cava -p "$c"',
            "sh", m.sourceName]
        stdout: SplitParser {
            onRead: (line) => {
                const p = line.split(";").filter(x => x !== "").map(x => parseInt(x) || 0)
                m.level = p.length ? Math.min(1, Math.max.apply(null, p) / 1000 * 1.4) : 0
            }
        }
    }
    // l'historique avance d'une barre toutes les 80 ms, et défile en continu entre deux (60 i/s)
    readonly property real step: (m.width - 27 * 3) / 28 + 3
    property real phase: 0
    FrameAnimation {
        running: m.active
        onTriggered: {
            m.phase += Math.min(0.05, frameTime) / 0.08
            while (m.phase >= 1) { m.phase -= 1; const v = m.muted ? 0 : m.level; m.hist = m.hist.concat([v]).slice(-29) }
        }
    }
    Row {
        spacing: 3
        height: m.height
        x: -m.phase * m.step
        Repeater {
            model: 29
            delegate: Rectangle {
                required property int index
                readonly property real v: m.hist[m.hist.length - 29 + index] || 0
                width: (m.width - 27 * 3) / 28; height: Math.max(3, m.height * (0.08 + 0.92 * v))
                anchors.verticalCenter: parent.verticalCenter
                radius: 2; color: m.cc ? m.cc.t.acc : "gray"; opacity: v > 0.02 ? 1 : 0.35
            }
        }
    }
}
