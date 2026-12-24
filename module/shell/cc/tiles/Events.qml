// Les événements du jour (agenda Google via l'adresse iCal secrète).
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property var today: {
        r.cc.nowTick
        const n = new Date(); return (r.cc.events || []).filter(e => { const d = new Date(e.start); return d.toDateString() === n.toDateString() })
    }
    Item {
        id: head; width: parent.width; height: 16
        TileHead { cc: r.cc; icon: "clock"; text: r.cc.tr("Aujourd'hui", "Today"); height: 16 }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; px: 12.5; text: r.cc.tr("Google Agenda", "Google Calendar") }
    }
    Label { visible: !r.today.length; y: head.height + 10; cc: r.cc; muted: true; px: 13.5; width: parent.width
        text: r.cc.agendaConfigured ? r.cc.tr("Rien de prévu", "Nothing planned") : r.cc.tr("Ajoute ton agenda dans Réglages > Général", "Add your calendar in Settings > General") }
    Grid {
        y: head.height + 4; width: parent.width; height: parent.height - y
        columns: r.tile.rs > 1 ? 1 : (r.tile.cs >= 6 ? 4 : 2); spacing: 6
        Repeater {
            model: r.today.slice(0, r.tile.rs > 1 ? 4 : (r.tile.cs >= 6 ? 4 : 2))
            delegate: Rectangle {
                required property var modelData
                width: (parent.width - (parent.columns - 1) * 6) / parent.columns; height: 34; radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.surf
                Rectangle { width: 3; height: parent.height - 12; x: 6; anchors.verticalCenter: parent.verticalCenter; radius: 2; color: r.cc.t.acc }
                Column { x: 16; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 22
                    Label { cc: r.cc; bold: true; px: 13.5; text: modelData.title; width: parent.width }
                    Label { cc: r.cc; muted: true; px: 11.5; text: modelData.allDay ? r.cc.tr("Toute la journée", "All day") : Qt.formatTime(new Date(modelData.start), "HH:mm") + " - " + Qt.formatTime(new Date(modelData.end), "HH:mm") } }
            }
        }
    }
}
