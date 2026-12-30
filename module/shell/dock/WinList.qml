// Clic sur une appli qui a plusieurs fenêtres : la liste, avec une miniature et l'état de chacune.
// Clic : y aller. Croix ou clic du milieu : la fermer. Rester dessus : la voir seule sur l'écran. Flèches et Entrée aussi.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../components"
import ".."

PopupWindow {
    id: wl
    property var app: null              // l'appli du dock (entrée, fenêtres), tenue à jour par le dock
    readonly property var t: Theme.t
    readonly property var wins: app ? app.windows : []
    readonly property var byId: { const o = {}; wins.forEach(w => o[w.id] = w); return o }
    readonly property string name: !app ? "" : app.entry ? app.entry.name : (app.cls || app.key)
    readonly property string iconSrc: app && app.entry && app.entry.icon ? Quickshell.iconPath(app.entry.icon, true) : ""
    readonly property real rowH: 66
    property int sel: -1                // ligne choisie au clavier
    onWinsChanged: if (visible && wins.length < 2) visible = false
    signal launch(var entry)

    color: "transparent"
    implicitWidth: 400
    implicitHeight: 6 + Math.min(8, wins.length) * rowH + 54 + 8
    grabFocus: true
    visible: false
    anchor.edges: Edges.Top
    anchor.gravity: Edges.Top
    anchor.margins.bottom: 10
    BackgroundEffect.blurRegion: Config.glass ? blur : null
    Region { id: blur; x: box.x; y: box.y; width: box.width; height: box.height; radius: box.radius }

    function openOn(item) { sel = -1; anchor.item = item; visible = true; pop.restart(); keys.forceActiveFocus() }
    function go(w) { if (!w) return; visible = false; Bridge.activate(w.id) }
    // « Page - Mozilla Firefox » : le nom de l'appli est déjà en bas de la liste
    function title(w) { const m = /^(.+) [\u2014\u2013-] ([^\u2014\u2013]+)$/.exec(w.title || ""); return m && name && m[2].toLowerCase().indexOf(name.toLowerCase()) >= 0 ? m[1] : w.title || name }
    function status(w) {
        if (Bridge.active && Bridge.active.id === w.id) return Config.tr("Devant", "In front")
        if (w.attention) return Config.tr("Demande ton attention", "Needs your attention")
        if (w.minimized) return Config.tr("Réduite", "Minimized")
        const d = w.desktops || []
        if (d.length && d.indexOf("*") < 0 && d.indexOf(Bridge.currentDesktop) < 0) { const o = Bridge.desktops.find(x => x.id === d[0]); return o && o.name ? o.name : Config.tr("Autre bureau", "Other desktop") }
        return Config.tr("Ouverte", "Open")
    }

    // rester sur une ligne : KWin efface les autres fenêtres le temps de la regarder
    property string look: ""
    onLookChanged: if (look) lookT.restart(); else { lookT.stop(); if (peeking) { peeking = false; Bridge.peek([]) } }
    property bool peeking: false
    Timer { id: lookT; interval: 380; onTriggered: { wl.peeking = true; Bridge.peek([wl.look]) } }
    onVisibleChanged: if (!visible) look = ""

    Glass {
        id: box
        anchors.fill: parent; anchors.margins: 4
        radius: wl.t.radiusTile
        transformOrigin: Item.Bottom
        Item {
            id: keys
            focus: true
            Keys.onPressed: (e) => {
                const n = wl.wins.length
                if (e.key === Qt.Key_Escape) wl.visible = false
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) wl.sel = (wl.sel + 1) % n
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) wl.sel = (Math.max(0, wl.sel) + n - 1) % n
                else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && wl.sel >= 0) wl.go(wl.wins[wl.sel])
                else if (e.key === Qt.Key_Delete && wl.sel >= 0) Bridge.close(wl.wins[wl.sel].id)
                else return
                e.accepted = true
                if (wl.sel >= 0) fl.contentY = Math.max(0, Math.min(fl.contentHeight - fl.height, Math.max((wl.sel + 1) * wl.rowH - fl.height, Math.min(fl.contentY, wl.sel * wl.rowH))))
            }
        }
        Flickable {
            id: fl
            x: 6; y: 6; width: parent.width - 12; height: Math.min(8, wl.wins.length) * wl.rowH
            contentHeight: wl.wins.length * wl.rowH; clip: true; boundsBehavior: Flickable.StopAtBounds
            Column {
                width: parent.width
                Repeater {
                    model: ScriptModel { values: wl.visible ? wl.wins.map(w => w.id) : [] }     // par identifiant : un titre qui change ne relance pas la miniature
                    delegate: Item {
                        id: row
                        required property string modelData
                        required property int index
                        readonly property var w: wl.byId[modelData] || ({ id: "", title: "" })
                        readonly property bool front: !!Bridge.active && Bridge.active.id === modelData
                        width: fl.width; height: wl.rowH
                        Rectangle {
                            anchors.fill: parent; anchors.bottomMargin: 2
                            radius: Math.max(8, wl.t.radiusTile - 6)
                            color: row.front ? wl.t.soft : ma.containsMouse || xm.containsMouse || wl.sel === row.index ? wl.t.btnH : "transparent"
                            border.width: wl.sel === row.index ? 2 : 0; border.color: Theme.acc
                        }
                        Rectangle { visible: row.front; x: 1; width: 3; height: 22; radius: 1.5; color: Theme.acc; anchors.verticalCenter: parent.verticalCenter }
                        MouseArea {
                            id: ma
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onContainsMouseChanged: if (containsMouse) wl.look = row.modelData; else if (wl.look === row.modelData) wl.look = ""
                            onClicked: (e) => { if (e.button === Qt.MiddleButton) Bridge.close(row.modelData); else wl.go(row.w) }
                        }
                        ClippingRectangle {
                            id: shot
                            x: 9; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -1
                            width: 84; height: 52; radius: 8; color: wl.t.piste
                            readonly property bool live: !!th.item && th.item.ready
                            Loader {
                                id: th
                                anchors.fill: parent
                                active: wl.visible && !row.w.minimized && row.modelData !== ""
                                source: "WinThumb.qml"
                                onLoaded: item.uuid = row.modelData
                                opacity: shot.live ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: Motion.fast } }
                            }
                            Image {     // en attendant l'image, ou pour une fenêtre réduite : l'icône de l'appli
                                anchors.centerIn: parent; width: 30; height: 30; visible: !shot.live && wl.iconSrc !== ""
                                source: wl.iconSrc; sourceSize: Qt.size(60, 60); asynchronous: false; opacity: row.w.minimized ? 0.6 : 1
                            }
                            Icon { anchors.centerIn: parent; visible: !shot.live && wl.iconSrc === ""; name: "window"; size: 22; color: wl.t.mu }
                        }
                        Column {
                            anchors.left: shot.right; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 44; anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: wl.title(row.w); color: wl.t.tx; font.family: wl.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold }
                            Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: wl.status(row.w); color: row.w.attention ? wl.t.at : wl.t.mu; font.family: wl.t.fontBody; font.pixelSize: 12 }
                        }
                        Rectangle {
                            visible: ma.containsMouse || xm.containsMouse || wl.sel === row.index
                            anchors.right: parent.right; anchors.rightMargin: 9; anchors.verticalCenter: parent.verticalCenter
                            width: 28; height: 28; radius: 14; color: xm.containsMouse ? "#ef4444" : "transparent"
                            Icon { anchors.centerIn: parent; name: "x"; size: 13; color: xm.containsMouse ? "white" : wl.t.mu }
                            MouseArea { id: xm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Bridge.close(row.modelData) }
                        }
                    }
                }
            }
        }
        component Act: Rectangle {
            id: ac
            property string icon: ""
            property string text: ""
            signal clicked()
            width: acr.implicitWidth + 24; height: 32; radius: 16; color: am.containsMouse ? wl.t.btnH : wl.t.btn
            Bord {}
            Row { id: acr; anchors.centerIn: parent; spacing: 7
                Icon { name: ac.icon; size: 13; color: wl.t.tx; anchors.verticalCenter: parent.verticalCenter }
                Text { text: ac.text; color: wl.t.tx; font.family: wl.t.fontBody; font.pixelSize: 12; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter } }
            MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ac.clicked() }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 16; anchors.right: acts.left; anchors.rightMargin: 8; anchors.verticalCenter: acts.verticalCenter
            elide: Text.ElideRight; textFormat: Text.PlainText; text: wl.name; color: wl.t.tx; font.family: wl.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold
        }
        Row {
            id: acts
            anchors.right: parent.right; anchors.rightMargin: 10; anchors.bottom: parent.bottom; anchors.bottomMargin: 9; spacing: 7
            Act { icon: "grid"; text: Config.tr("Tout étaler", "Spread out"); onClicked: { const l = wl.wins.map(w => w.id); wl.visible = false; Bridge.spread(l) } }
            Act { visible: !!wl.app && !!wl.app.entry; icon: "plus"; text: Config.tr("Nouvelle", "New"); onClicked: { const e = wl.app.entry; wl.visible = false; wl.launch(e) } }
        }
    }
    ParallelAnimation { id: pop
        NumberAnimation { target: box; property: "opacity"; from: 0; to: 1; duration: Motion.fast }
        NumberAnimation { target: box; property: "scale"; from: 0.96; to: 1; duration: Motion.fast; easing.type: Easing.OutCubic } }
}
