// Vu-mètre du micro : cava écoute seulement le micro choisi (pas la musique), et seulement quand
// le centre de contrôle est ouvert sur cette tuile.
import QtQuick
import Quickshell
import Quickshell.Io
Row {
    id: m
    property var cc
    property bool muted: false
    property bool active: false
    property string sourceName: ""
    property var hist: []
    property real level: 0
    spacing: 3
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
    Timer { interval: 80; repeat: true; running: m.active
        onTriggered: { const v = m.muted ? 0 : m.level; m.hist = m.hist.concat([v]).slice(-28) } }
    Repeater {
        model: 28
        delegate: Rectangle {
            required property int index
            readonly property real v: m.hist[m.hist.length - 28 + index] || 0
            width: (m.width - 27 * 3) / 28; height: Math.max(3, m.height * (0.08 + 0.92 * v))
            anchors.verticalCenter: parent.verticalCenter
            radius: 2; color: m.cc ? m.cc.t.acc : "gray"; opacity: v > 0.02 ? 1 : 0.35
        }
    }
}
