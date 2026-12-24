// Menu d'une appli de fond (Discord, Steam...), dessiné aux couleurs de l'ambiance au lieu
// du menu KDE. Sous-menus ouverts sur place, avec un retour.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../components"
import ".."

PopupWindow {
    id: pm
    property var rootMenu: null
    property var stack: []
    color: "transparent"
    implicitWidth: 268
    implicitHeight: col.height + 16
    grabFocus: true
    visible: false
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.top: 8

    // On n'ouvre pas dans le même instant : l'infobulle (ou un autre menu) doit d'abord avoir
    // disparu, sinon Wayland refuse le nouveau menu et rien ne s'affiche (il fallait recliquer).
    property Item pendItem: null
    property var pendMenu: null
    function openFor(item, menu) {
        pendItem = item; pendMenu = menu
        if (visible) visible = false
        openT.restart()
    }
    Timer {
        id: openT; interval: 70
        onTriggered: {
            if (!pm.pendItem) return
            pm.anchor.item = pm.pendItem
            pm.rootMenu = pm.pendMenu
            pm.stack = [pm.pendMenu]
            pm.visible = true
            pop.restart()
        }
    }
    QsMenuOpener { id: opener; menu: pm.stack.length ? pm.stack[pm.stack.length - 1] : null }

    BackgroundEffect.blurRegion: Config.glass ? blur : null
    Region { id: blur; x: 4; y: 4; width: pm.width - 8; height: pm.height - 8; radius: box.radius }
    Glass {
        id: box
        anchors.fill: parent
        anchors.margins: 4
        radius: Theme.rc + 3
        transformOrigin: Item.Top
        Column {
            id: col
            x: 6; y: 6
            width: parent.width - 12
            Rectangle {   // retour au menu parent
                visible: pm.stack.length > 1
                width: col.width; height: 30; radius: 9
                color: bma.containsMouse ? Theme.t.track : "transparent"
                Row { x: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                    Icon { name: "left"; size: 14; color: Theme.t.mu; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: Config.tr("Retour", "Back"); color: Theme.t.mu; font.family: Theme.t.fontBody; font.pixelSize: 12; font.bold: true } }
                MouseArea { id: bma; anchors.fill: parent; hoverEnabled: true; onClicked: pm.stack = pm.stack.slice(0, -1) }
            }
            Repeater {
                model: opener.children
                delegate: Item {
                    id: en
                    required property var modelData
                    width: col.width
                    height: modelData.isSeparator ? 9 : 36
                    Rectangle { visible: en.modelData.isSeparator; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.t.track }
                    Rectangle {
                        visible: !en.modelData.isSeparator
                        anchors.fill: parent
                        radius: Math.max(4, Theme.rc - 3)
                        readonly property bool hot: ema.containsMouse && en.modelData.enabled
                        color: hot ? Theme.t.soft : "transparent"
                        opacity: en.modelData.enabled ? 1 : 0.45
                        Row {
                            x: 10; anchors.verticalCenter: parent.verticalCenter
                            spacing: 10
                            Rectangle {   // case cochée ou bouton radio
                                visible: en.modelData.buttonType !== 0
                                width: 14; height: 14; radius: en.modelData.buttonType === 2 ? 7 : 4
                                anchors.verticalCenter: parent.verticalCenter
                                color: en.modelData.checkState === Qt.Checked ? (Theme.acc) : "transparent"
                                border.width: 1.5; border.color: Theme.acc
                            }
                            Text {
                                text: String(en.modelData.text || "").replace(/&(?!&)/g, "")
                                width: col.width - 60
                                elide: Text.ElideRight
                                color: Theme.t.tx
                                font.family: Theme.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold
                            }
                        }
                        Icon { visible: en.modelData.hasChildren; name: "right"; size: 13; color: Theme.t.mu
                            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter }
                        MouseArea {
                            id: ema
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!en.modelData.enabled) return
                                if (en.modelData.hasChildren) { pm.stack = pm.stack.concat([en.modelData]); return }
                                ShellState.ccOpen = false   // l'action peut ouvrir une fenêtre
                                en.modelData.triggered()
                                pm.visible = false
                            }
                        }
                    }
                }
            }
        }
    }
    ParallelAnimation { id: pop
        NumberAnimation { target: box; property: "opacity"; from: 0; to: 1; duration: Motion.fast }
        NumberAnimation { target: box; property: "scale"; from: 0.96; to: 1; duration: Motion.fast; easing.type: Easing.OutCubic } }
}
