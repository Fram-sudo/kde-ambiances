import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property var tasks: { r.cc.dataRev; return r.cc.store.tasks || [] }
    TileHead { id: head; cc: r.cc; icon: "list"; text: r.cc.tr("Tâches", "Tasks") }
    ListView {
        id: taskList
        y: head.height + 6; width: parent.width; height: parent.height - y - 30
        clip: true; spacing: 4; model: r.tasks
        delegate: Row {
            required property var modelData; required property int index
            spacing: 8; height: 22
            Check { cc: r.cc; tip: modelData.done ? r.cc.tr("C'est fait", "Done") : r.cc.tr("À faire", "To do"); tipSub: modelData.done ? r.cc.tr("Clique pour décocher", "Click to untick") : r.cc.tr("Clique quand c'est fini", "Click when it's done"); checked: modelData.done; anchors.verticalCenter: parent.verticalCenter
                onToggled: (on) => { r.cc.store.tasks[index].done = on; r.cc.saveData() } }
            Label { cc: r.cc; px: 13.5; text: modelData.text; opacity: modelData.done ? 0.5 : 1; font.strikeout: modelData.done; width: r.width - 60; anchors.verticalCenter: parent.verticalCenter }
            IconButton { cc: r.cc; size: 20; round: true; icon: "x"; bg: "transparent"; tip: r.cc.tr("Supprimer", "Delete"); anchors.verticalCenter: parent.verticalCenter
                onClicked: {
                    const gone = r.cc.store.tasks.splice(index, 1)[0], at = index
                    r.cc.saveData()
                    r.cc.toast(r.cc.tr("Tâche supprimée", "Task deleted"), () => { r.cc.store.tasks.splice(at, 0, gone); r.cc.saveData() })
                } }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom; width: parent.width; height: 26; radius: 13; color: r.cc.t.piste
        Bord { tone: "champ" }
        TextInput { id: inp; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; verticalAlignment: TextInput.AlignVCenter; color: r.cc.t.tx; font.pixelSize: 12; font.family: r.cc.t.fontBody; clip: true
            onAccepted: { if (text.trim()) { r.cc.store.tasks.push({ text: text.trim(), done: false }); r.cc.saveData(); text = "" } }
            Label { cc: r.cc; muted: true; px: 13.5; text: r.cc.tr("Nouvelle tâche…", "New task…"); visible: !inp.text && !inp.activeFocus; anchors.verticalCenter: parent.verticalCenter } }
    }
    ScrollHint { target: taskList; color: r.cc.tileBg; accent: r.cc.t.acc }
}
