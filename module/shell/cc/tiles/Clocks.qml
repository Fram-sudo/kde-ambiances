// Horloges du monde (fuseaux IANA, réglables dans le fichier de données).
import QtQuick
import "../../components"
Grid {
    id: r
    property var cc; property var tile
    readonly property var list: { r.cc.dataRev; return r.cc.store.clocks || [] }
    columns: r.tile.cs <= 2 ? 2 : 4
    spacing: 6
    readonly property int rowsN: Math.ceil(list.length / columns)
    function timeIn(tz) {
        r.cc.nowTick
        try { return new Date().toLocaleTimeString(r.cc.h12 ? "en-US" : "fr-FR", { timeZone: tz, hour: "2-digit", minute: "2-digit" }) } catch (e) { return "--:--" }
    }
    Repeater {
        model: r.list
        delegate: Rectangle {
            required property var modelData
            width: (r.width - (r.columns - 1) * 6) / r.columns; height: (r.height - (r.rowsN - 1) * 6) / r.rowsN
            radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.surf
            Column { anchors.centerIn: parent
                Label { cc: r.cc; display: true; bold: true; px: 16; text: r.timeIn(modelData[1]); anchors.horizontalCenter: parent.horizontalCenter }
                Label { cc: r.cc; muted: true; px: 10; text: modelData[0]; anchors.horizontalCenter: parent.horizontalCenter } }
        }
    }
}
