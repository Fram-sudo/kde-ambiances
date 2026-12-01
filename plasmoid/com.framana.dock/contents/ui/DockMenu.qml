// Menu du clic droit sur une appli du dock, dans une petite fenêtre aux couleurs de l'ambiance.
import QtQuick
import org.kde.plasma.core as PlasmaCore

PlasmaCore.Dialog {
    id: dlg
    property var t
    property bool fr: true
    property int edge: PlasmaCore.Types.BottomEdge
    property var isPinned: function (url) { return false }
    property var target: null
    signal newInstance(int index)
    signal closeTask(int index)
    signal togglePin(var url, bool pinned)

    type: PlasmaCore.Dialog.PopupMenu
    flags: Qt.WindowStaysOnTopHint
    hideOnWindowDeactivate: true
    location: edge
    visible: false

    property var entries: []
    function openFor(slot) {
        target = slot
        const m = slot.model
        const url = m.LauncherUrlWithoutIcon
        const pinned = isPinned(url)
        const e = [{ sec: m.AppName || m.display || "" }]
        e.push({ label: fr ? "Nouvelle fenêtre" : "New window", act: () => newInstance(slot.index) })
        if (url) e.push({ label: pinned ? (fr ? "Retirer du dock" : "Unpin from dock") : (fr ? "Garder dans le dock" : "Keep in dock"), check: pinned, act: () => togglePin(url, pinned) })
        if (!m.IsLauncher) {
            e.push({ sep: true })
            e.push({ label: m.IsGroupParent ? (fr ? "Fermer toutes les fenêtres" : "Close all windows") : (fr ? "Fermer" : "Close"), danger: true, act: () => closeTask(slot.index) })
        }
        entries = e
        visualParent = slot
        visible = true
    }

    mainItem: Column {
        id: col
        width: 220
        Repeater {
            model: dlg.entries
            delegate: Item {
                required property var modelData
                width: col.width
                height: modelData.sep ? 9 : modelData.sec !== undefined ? 26 : 32
                Rectangle { visible: !!parent.modelData.sep; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: dlg.t ? dlg.t.bd : "gray" }
                Text {
                    visible: parent.modelData.sec !== undefined
                    x: 10; y: 7
                    text: String(parent.modelData.sec || "").toUpperCase()
                    font.family: dlg.t ? dlg.t.fontBody : ""; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.2
                    color: dlg.t ? dlg.t.mu : "gray"
                }
                Rectangle {
                    visible: !parent.modelData.sep && parent.modelData.sec === undefined
                    anchors.fill: parent
                    radius: 9
                    readonly property bool hot: ma.containsMouse
                    color: hot ? (parent.modelData.danger ? "#ef4444" : dlg.t.acc) : "transparent"
                    Text {
                        x: 12; anchors.verticalCenter: parent.verticalCenter
                        text: parent.parent.modelData.label || ""
                        font.family: dlg.t ? dlg.t.fontBody : ""; font.pixelSize: 12; font.bold: true
                        color: parent.hot ? (parent.parent.modelData.danger ? "white" : dlg.t.af) : (parent.parent.modelData.danger ? "#ef4444" : dlg.t.tx)
                    }
                    Rectangle {
                        visible: !!parent.parent.modelData.check
                        anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                        width: 8; height: 8; radius: 4
                        color: parent.hot ? dlg.t.af : dlg.t.acc
                    }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { dlg.visible = false; const a = parent.parent.modelData.act; if (a) a() } }
                }
            }
        }
    }
}
