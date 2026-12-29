// Horloges du monde : 1 à 6 villes (clic droit : « Choisir les villes… »). Heures calculées par le système.
import QtQuick
import "../../components"
Grid {
    id: r
    property var cc; property var tile
    readonly property var list: { r.cc.dataRev; return r.cc.store.clocks || [] }
    columns: Math.max(1, Math.min(list.length, r.tile.cs <= 2 ? 2 : (list.length > 4 ? 3 : 4)))
    spacing: 6
    readonly property int rowsN: Math.ceil(list.length / columns)
    Repeater {
        model: r.list
        delegate: Rectangle {
            required property var modelData
            width: (r.width - (r.columns - 1) * 6) / r.columns; height: (r.height - (r.rowsN - 1) * 6) / r.rowsN
            radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.surf
            Relief { cc: r.cc; pressed: kma.pressed }
            MouseArea { id: kma; anchors.fill: parent; acceptedButtons: Qt.LeftButton; cursorShape: Qt.PointingHandCursor; onClicked: r.cc.clocksOpen = true }
            Column { anchors.centerIn: parent
                Label { cc: r.cc; display: true; bold: true; px: 16; text: r.cc.timeIn(modelData[1]); anchors.horizontalCenter: parent.horizontalCenter }
                Label { cc: r.cc; muted: true; px: 11.5; text: modelData[0]; anchors.horizontalCenter: parent.horizontalCenter } }
        }
    }
}
