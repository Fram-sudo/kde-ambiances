// Menu d'une appli de fond (Discord, Steam...), dessiné aux couleurs de l'ambiance au lieu
// du menu KDE. Sous-menus ouverts sur place, avec un retour.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../components"
import ".."

PopupWindow {
    id: pm
    property var stack: []
    color: "transparent"
    implicitWidth: 268
    // hauteur comptée d'avance : la fenêtre s'ouvre tout de suite à la bonne taille
    implicitHeight: 12 + 8 + entries.reduce((h, e) => h + (e.isSeparator ? 9 : 36), 0) + (stack.length > 1 ? 30 : 0) + (entries.length ? 0 : 36)
    grabFocus: true
    visible: false
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    // 10 px de vide sous la pastille : icône de 30 dans 46 (8 dessous), moins les 4 px de marge de la fenêtre.
    // Négatif : c'est ce qui descend le point d'accroche (margins.top ne change rien en bas).
    anchor.margins.bottom: -14

    // Le menu appartient à l'appli : il est demandé par D-Bus et met un moment à arriver, surtout quand
    // l'appli vient de se lancer. On le demande dès que la souris passe sur l'icône (prepare), et au clic
    // on attend qu'il soit là avant d'ouvrir : sinon la fenêtre s'ouvrait vide et il fallait recliquer.
    // On laisse aussi 70 ms à l'infobulle (ou à un autre menu) pour disparaître, sinon Wayland refuse le nouveau.
    property Item pendItem: null          // icône cliquée, menu en route
    property var tray: null
    property int waited: 0
    readonly property var entries: opener.children.values || []
    function prepare(t) { cool.stop(); early.menu = Qt.binding(() => t.menu) }
    function release() { cool.restart() }
    QsMenuOpener { id: early }
    Timer { id: cool; interval: 4000; onTriggered: early.menu = null }
    function openFor(item, t) {
        if (pendItem === item) return     // déjà en route
        bornAt = 0; again = false
        if (visible) visible = false
        pendItem = item; lastItem = item; tray = t; waited = 0
        stack = t.menu ? [t.menu] : []
        openT.restart()
    }
    function cancel() { openT.stop(); pendItem = null; bornAt = 0 }
    // refermé par Wayland à peine ouvert (moins de 0,2 s) : personne n'a cliqué ailleurs, on le rouvre une fois
    property real bornAt: 0
    property bool again: false
    property Item lastItem: null
    Timer {
        id: openT; interval: 35; repeat: true
        onTriggered: {
            pm.waited += interval
            if (!pm.pendItem || !pm.tray) { pm.cancel(); return }
            if (!pm.stack.length && pm.tray.menu) pm.stack = [pm.tray.menu]
            // pas de menu du tout : comme un clic normal, l'appli s'ouvre
            if (!pm.stack.length) { if (pm.waited > 600) { const t = pm.tray; pm.cancel(); ShellState.ccOpen = false; t.activate() } return }
            if (pm.waited < 70 || (!pm.entries.length && pm.waited < 2000)) return
            pm.anchor.item = pm.pendItem
            pm.cancel()
            pm.visible = true
            pm.bornAt = Date.now()
            pop.restart()
        }
    }
    onVisibleChanged: {
        if (visible) return
        if (bornAt && Date.now() - bornAt < 200 && !again && lastItem) { again = true; bornAt = 0; pendItem = lastItem; waited = 0; openT.restart(); return }
        bornAt = 0
        Qt.callLater(() => { if (!pm.visible && !pm.pendItem) pm.stack = [] })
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
            Text { visible: !pm.entries.length; width: col.width; height: 36; leftPadding: 10; verticalAlignment: Text.AlignVCenter; color: Theme.t.mu; font.family: Theme.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold
                text: Config.tr("Cette appli n'a pas envoyé de menu", "This app didn't send a menu") }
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
                                pm.cancel(); pm.visible = false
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
