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
    readonly property string what: ({ logout: Config.tr("La déconnexion", "Log out"), restart: Config.tr("Le redémarrage", "Restart"), power: Config.tr("L'extinction", "Shut down") })[b.kind] || Config.tr("L'action", "This")

    BackgroundEffect.blurRegion: Region { x: Config.glass ? card.x : 0; y: Config.glass ? card.y : 0; width: Config.glass ? card.width : 0; height: Config.glass ? card.height : 0; radius: card.radius }
    Glass {
        id: card
        anchors.centerIn: parent
        width: 500; height: col.height + 40; radius: n.t.radius
        Column {
            id: col
            x: 22; y: 20; width: parent.width - 44; spacing: 12
            Row { spacing: 10
                Icon { name: "bell"; size: 20; color: n.t.acc; anchors.verticalCenter: parent.verticalCenter }
                Text { text: n.what + Config.tr(" n'a pas abouti", " did not finish"); color: n.t.tx; font.family: n.t.fontDisplay; font.pixelSize: 21; font.weight: Font.DemiBold } }
            Text { width: parent.width; wrapMode: Text.WordWrap; color: n.t.mu; font.family: n.t.fontBody; font.pixelSize: 13
                text: n.b.windows.length ? Config.tr("Une application te demande peut-être quelque chose (enregistrer un document...). Fenêtres encore ouvertes :", "An app may be asking you something (save a document...). Windows still open:")
                                        : Config.tr("KDE n'a pas fermé la session. Une application l'a peut-être annulé.", "KDE did not close the session. An app may have cancelled it.") }
            Column { width: parent.width; spacing: 4; visible: n.b.windows.length > 0
                Repeater { model: n.b.windows
                    delegate: Text { required property string modelData; width: parent.width; elide: Text.ElideRight; text: "•  " + modelData
                        color: n.t.tx; font.family: n.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold } } }
            Row { anchors.right: parent.right; spacing: 8
                Rectangle { width: 110; height: 34; radius: 17; color: n.t.surf
                    Text { anchors.centerIn: parent; text: Config.tr("Fermer", "Close"); color: n.t.tx; font.family: n.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.blocked = null } }
                Rectangle { width: 120; height: 34; radius: 17; color: n.t.acc
                    Text { anchors.centerIn: parent; text: Config.tr("Réessayer", "Try again"); color: n.t.af; font.family: n.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.retrySession() } } }
        }
    }
}
