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
    visible: modelData === Quickshell.screens[0] && Notifs.popups.length > 0 && !Bridge.gameFullscreen   // notifications cachées en jeu seulement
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
                height: body.height + 26
                // « carte douce » : fond plein de l'ambiance, aucun contour
                radius: 18
                color: Theme.solid
                border.width: 0
                property date born: new Date()
                property int ago: 0
                Timer { interval: 30000; repeat: true; running: true; onTriggered: card.ago = Math.floor((Date.now() - card.born) / 60000) }
                x: 400
                Component.onCompleted: slideIn.start()
                NumberAnimation { id: slideIn; target: card; property: "x"; from: 400; to: 0; duration: Motion.normal; easing.type: Easing.OutCubic }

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
                    x: 13; y: 13
                    spacing: 11
                    width: parent.width - 24
                    Item {   // pastille ronde : la photo de l'expéditeur, sinon l'icône de l'appli sur la couleur de l'ambiance
                        width: 38; height: 38
                        Rectangle {
                            anchors.fill: parent; radius: 19; color: Theme.acc
                            visible: !card.n.image
                            IconImage { anchors.centerIn: parent; implicitSize: 22; visible: source !== ""; source: card.n.appIcon ? Quickshell.iconPath(card.n.appIcon, true) : "" }
                            Icon { anchors.centerIn: parent; visible: !card.n.appIcon; name: "bell"; size: 18; color: Theme.t.af }
                        }
                        RoundArt { anchors.fill: parent; radius: 19; visible: !!card.n.image; source: card.n.image || "" }
                    }
                    Column {
                        width: parent.width - 49
                        spacing: 3
                        Item {   // appli à gauche, moment à droite ; un point rouge si c'est urgent
                            width: parent.width; height: 15
                            Row {
                                spacing: 6
                                Rectangle { visible: card.n.urgency === NotificationUrgency.Critical; width: 7; height: 7; radius: 3.5; color: "#ef4444"; anchors.verticalCenter: parent.verticalCenter }
                                Text { text: card.n.appName; color: Theme.t.mu; font.family: Theme.t.fontBody; font.pixelSize: 11; elide: Text.ElideRight; width: Math.min(implicitWidth, card.width - 150) }
                            }
                            Text { anchors.right: parent.right; color: Theme.t.mu; font.family: Theme.t.fontBody; font.pixelSize: 11
                                text: card.ago < 1 ? Config.tr("maintenant", "now") : Config.tr("il y a " + card.ago + " min", card.ago + " min ago") }
                        }
                        Text { text: card.n.summary; color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold; width: parent.width; elide: Text.ElideRight }
                        Text {
                            visible: text !== ""
                            text: card.n.body
                            textFormat: Text.StyledText
                            color: Theme.t.tx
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
                                    width: at.implicitWidth + 12; height: 24; radius: 12
                                    color: am.containsMouse ? Theme.t.tl : "transparent"
                                    Text { id: at; anchors.centerIn: parent; text: modelData.text; font.family: Theme.t.fontBody; font.pixelSize: 12; font.bold: true
                                        color: Theme.acc }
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
