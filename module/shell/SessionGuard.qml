// Avant d'éteindre, de redémarrer, de se déconnecter ou de mettre en veille : si quelque chose
// bloquerait, on le dit AVANT (comme Windows), sans rien avoir fermé. Annuler = rien ne se passe.
// « … quand même » lance la transition puis l'action. Un clic sur une appli l'amène devant.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

PanelWindow {
    id: g
    required property var modelData
    screen: modelData
    visible: !!ShellState.guard
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-guard"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    readonly property var t: Theme.t
    readonly property bool primary: modelData === Quickshell.screens[0]
    readonly property var gd: ShellState.guard || { kind: "", items: [] }
    readonly property var words: ({
        logout: [Config.tr("Ces applications empêchent la déconnexion", "These apps are preventing log out"), Config.tr("Se déconnecter quand même", "Log out anyway")],
        restart: [Config.tr("Ces applications empêchent le redémarrage", "These apps are preventing restart"), Config.tr("Redémarrer quand même", "Restart anyway")],
        power: [Config.tr("Ces applications empêchent l'extinction", "These apps are preventing shutdown"), Config.tr("Éteindre quand même", "Shut down anyway")],
        sleep: [Config.tr("Ces applications empêchent la mise en veille", "These apps are preventing sleep"), Config.tr("Mettre en veille quand même", "Sleep anyway")]
    })[gd.kind] || ["", ""]

    Rectangle {   // fond assombri
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.45)
        opacity: g.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
        MouseArea { anchors.fill: parent }   // rien derrière ne réagit
    }
    Item { focus: g.visible; Keys.onEscapePressed: ShellState.guard = null }

    Rectangle {
        id: card
        visible: g.primary
        anchors.centerIn: parent
        width: 520; height: col.height + 44; radius: g.t.radius
        color: g.t.bg; border.width: 1; border.color: g.t.bd
        scale: g.visible ? 1 : 0.96
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
        Column {
            id: col
            x: 24; y: 22; width: parent.width - 48; spacing: 14
            Text { width: parent.width; wrapMode: Text.WordWrap; text: g.words[0]
                color: g.t.tx; font.family: g.t.fontDisplay; font.pixelSize: 20; font.weight: Font.DemiBold }
            Text { width: parent.width; wrapMode: Text.WordWrap; color: g.t.mu; font.family: g.t.fontBody; font.pixelSize: 13
                text: Config.tr("Rien n'a été fermé. Enregistre ton travail, puis recommence, ou continue quand même.",
                                "Nothing has been closed. Save your work and try again, or continue anyway.") }
            Column {
                width: parent.width; spacing: 6
                Repeater {
                    model: g.gd.items
                    delegate: Rectangle {
                        required property var modelData
                        width: parent.width; height: 48; radius: g.t.radiusTile
                        color: rowMa.containsMouse && modelData.win ? g.t.track : g.t.tl
                        Row {
                            x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 12
                            Image { width: 26; height: 26; sourceSize.width: 52; sourceSize.height: 52; anchors.verticalCenter: parent.verticalCenter   // pas d'async : KIconLoader
                                source: Quickshell.iconPath(String(modelData.icon || "").toLowerCase(), "application-x-executable") }
                            Column { anchors.verticalCenter: parent.verticalCenter; width: card.width - 48 - 60
                                Text { width: parent.width; elide: Text.ElideRight; text: modelData.app
                                    color: g.t.tx; font.family: g.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold }
                                Text { width: parent.width; elide: Text.ElideRight; text: modelData.why
                                    color: g.t.mu; font.family: g.t.fontBody; font.pixelSize: 12 } }
                        }
                        MouseArea { id: rowMa; anchors.fill: parent; hoverEnabled: true; enabled: !!modelData.win
                            cursorShape: modelData.win ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: { Bridge.activate(modelData.win); ShellState.guard = null } }
                    }
                }
            }
            Row {
                anchors.right: parent.right; spacing: 8
                Rectangle { width: 120; height: 36; radius: 18; color: g.t.track
                    Text { anchors.centerIn: parent; text: Config.tr("Annuler", "Cancel"); color: g.t.tx; font.family: g.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.guard = null } }
                Rectangle { width: anyway.implicitWidth + 36; height: 36; radius: 18; color: g.t.acc
                    Text { id: anyway; anchors.centerIn: parent; text: g.words[1]; color: g.t.af; font.family: g.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.runSession(g.gd.kind) } }
            }
        }
    }
}
