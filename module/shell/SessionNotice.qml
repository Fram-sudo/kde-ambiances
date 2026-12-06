// Message quand une déconnexion, un redémarrage ou une extinction n'aboutit pas : quelles fenêtres
// sont encore ouvertes (souvent une appli qui demande d'enregistrer), avec Réessayer ou Fermer.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

PanelWindow {
    id: n
    required property var modelData
    screen: modelData
    visible: !!ShellState.blocked && modelData === Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-session"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    mask: Region { item: card }
    readonly property var t: Theme.t
    readonly property var b: ShellState.blocked || { kind: "", windows: [] }
    readonly property string what: ({ logout: "La déconnexion", restart: "Le redémarrage", power: "L'extinction" })[b.kind] || "L'action"

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 460; height: col.height + 40; radius: n.t.radius
        color: n.t.bg; border.width: 1; border.color: n.t.bd
        Column {
            id: col
            x: 22; y: 20; width: parent.width - 44; spacing: 12
            Row { spacing: 10
                Icon { name: "bell"; size: 20; color: n.t.acc; anchors.verticalCenter: parent.verticalCenter }
                Text { text: n.what + " n'a pas abouti"; color: n.t.tx; font.family: n.t.fontDisplay; font.pixelSize: 18; font.weight: Font.DemiBold } }
            Text { width: parent.width; wrapMode: Text.WordWrap; color: n.t.mu; font.family: n.t.fontBody; font.pixelSize: 13
                text: n.b.windows.length ? "Une application te demande peut-être quelque chose (enregistrer un document...). Fenêtres encore ouvertes :"
                                        : "KDE n'a pas fermé la session. Une application l'a peut-être annulé." }
            Column { width: parent.width; spacing: 4; visible: n.b.windows.length > 0
                Repeater { model: n.b.windows
                    delegate: Text { required property string modelData; width: parent.width; elide: Text.ElideRight; text: "•  " + modelData
                        color: n.t.tx; font.family: n.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold } } }
            Row { anchors.right: parent.right; spacing: 8
                Rectangle { width: 110; height: 34; radius: 17; color: n.t.track
                    Text { anchors.centerIn: parent; text: "Fermer"; color: n.t.tx; font.family: n.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.blocked = null } }
                Rectangle { width: 120; height: 34; radius: 17; color: n.t.acc
                    Text { anchors.centerIn: parent; text: "Réessayer"; color: n.t.af; font.family: n.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.retrySession() } } }
        }
    }
}
