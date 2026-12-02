// Bulles de notification, en haut à droite sous la barre, aux couleurs de l'ambiance.
// Elles glissent depuis la droite, restent tant que la souris est dessus, et s'en vont seules.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Notifications
import "../components"
import ".."

PanelWindow {
    id: pw
    property var modelData
    screen: modelData
    anchors { top: true; right: true }
    margins { top: 62; right: 12 }
    implicitWidth: 380
    implicitHeight: Math.max(1, col.height + 8)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-notifications"
    // seulement sur l'écran principal, et jamais par-dessus un jeu
    visible: modelData === Quickshell.screens[0] && Notifs.popups.length > 0 && !ShellState.hideForGame
    mask: Region { item: col }

    Column {
        id: col
        width: parent.width
        spacing: 10
        Repeater {
            model: Notifs.popups
            delegate: Rectangle {
                id: card
                required property var modelData
                readonly property var n: modelData
                width: col.width
                height: body.height + 24
                radius: Math.min(Theme.t.radiusTile + 4, 22)
                color: Theme.solid
                border.width: 1
                border.color: n.urgency === NotificationUrgency.Critical ? "#ef4444" : Theme.t.bd
                x: 400
                Component.onCompleted: slideIn.start()
                NumberAnimation { id: slideIn; target: card; property: "x"; from: 400; to: 0; duration: 260; easing.type: Easing.OutCubic }

                Timer {   // disparition automatique (pas pour les urgences)
                    interval: card.n.expireTimeout > 0 ? card.n.expireTimeout : 6500
                    running: card.n.urgency !== NotificationUrgency.Critical && !hover.containsMouse
                    onTriggered: Notifs.dismissPopup(card.n)
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (m) => {
                        if (m.button === Qt.LeftButton) {
                            const d = (card.n.actions || []).find(a => a.identifier === "default")
                            if (d) d.invoke()
                        }
                        Notifs.dismissPopup(card.n)
                    }
                }
                Row {
                    id: body
                    x: 12; y: 12
                    spacing: 12
                    width: parent.width - 24
                    Rectangle {
                        width: 38; height: 38; radius: 12
                        color: Theme.t.tl
                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: 24
                            visible: source !== ""
                            source: card.n.image || (card.n.appIcon ? Quickshell.iconPath(card.n.appIcon, true) : "")
                        }
                        Icon { anchors.centerIn: parent; visible: !card.n.image && !card.n.appIcon; name: "bell"; size: 17; color: Theme.acc }
                    }
                    Column {
                        width: parent.width - 50
                        spacing: 3
                        Text { text: card.n.appName; color: Theme.t.mu; font.family: Theme.t.fontBody; font.pixelSize: 11; font.weight: Font.Bold; width: parent.width; elide: Text.ElideRight }
                        Text { text: card.n.summary; color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 14; font.weight: Font.ExtraBold; width: parent.width; elide: Text.ElideRight }
                        Text {
                            visible: text !== ""
                            text: card.n.body
                            textFormat: Text.StyledText
                            color: Theme.t.tx; opacity: 0.85
                            font.family: Theme.t.fontBody; font.pixelSize: 12
                            width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight
                            onLinkActivated: (l) => Qt.openUrlExternally(l)
                        }
                        Row {   // boutons d'action (Répondre, Ouvrir...)
                            visible: acts.count > 0
                            spacing: 6
                            topPadding: 4
                            Repeater {
                                id: acts
                                model: (card.n.actions || []).filter(a => a.identifier !== "default")
                                delegate: Rectangle {
                                    required property var modelData
                                    width: at.implicitWidth + 20; height: 26; radius: 13
                                    color: am.containsMouse ? Theme.acc : Theme.t.tl
                                    Text { id: at; anchors.centerIn: parent; text: modelData.text; font.family: Theme.t.fontBody; font.pixelSize: 11; font.bold: true
                                        color: am.containsMouse ? Theme.t.af : Theme.t.tx }
                                    MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { modelData.invoke(); Notifs.dismissPopup(card.n) } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
