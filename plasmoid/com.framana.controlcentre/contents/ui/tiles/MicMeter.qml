// Vu-mètre du micro par défaut (module son de Plasma). Isolé : s'il manque, la tuile reste utilisable.
import QtQuick
import org.kde.plasma.private.volume
Row {
    id: m
    property var cc
    property bool muted: false
    property var hist: []
    spacing: 3
    VolumeMonitor { id: mon; target: PreferredDevice.source }
    Timer { interval: 80; repeat: true; running: true
        onTriggered: { const v = m.muted ? 0 : Math.min(1, (mon.volume || 0) * 1.6); m.hist = m.hist.concat([v]).slice(-28) } }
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
