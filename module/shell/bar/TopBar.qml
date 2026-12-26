// Barre du haut de la maquette : trois pastilles qui flottent, sur la couche « superposée » de
// Wayland (au-dessus du plein écran). Les trois sont rangées en haut : elles descendent une par
// une quand la souris reste un quart de seconde sur le bord, juste au-dessus. Pendant un jeu,
// rien ne descend (les raccourcis clavier marchent toujours).
// Clic gauche : petit panneau sous le bouton. Clic droit : réglages KDE. Molette : règle.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../components"
import ".."

PanelWindow {
    id: bar
    property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: 170   // place pour la pastille du milieu quand elle grandit, et pour l'ombre
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    // « dock » : KWin la traite comme un panneau (elle reste là pendant « Afficher le bureau »)
    WlrLayershell.namespace: "dock"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    visible: true

    // jeu en plein écran (sauf si on a ouvert le centre au clavier) ou session verrouillée : tout reste rangé
    readonly property bool hidden: (Bridge.gameFullscreen && !ShellState.ccOpen && clock.ev !== "pray") || Bridge.locked
    readonly property bool forced: ShellState.ccOpen && !Bridge.locked
    // réglage « ce qui reste à l'écran » : jamais par-dessus une fenêtre en plein écran
    readonly property bool mayStay: !hidden && !ShellState.fullscreenActive
    BackgroundEffect.blurRegion: Config.glass ? blurs : null
    Region { id: blurs
        Region { x: left.x; y: left.y; width: bar.offL > -60 ? left.width : 0; height: left.height; radius: left.radius }
        Region { x: clock.x; y: clock.y; width: bar.offC > -60 - clock.height + 46 ? clock.width : 0; height: clock.height; radius: clock.radius }
        Region { x: right.x; y: right.y; width: bar.offR > -60 ? right.width : 0; height: right.height; radius: right.radius } }

    // une pastille descend : souris sur le bord au-dessus (après 120 ms), sur la pastille,
    // ou panneau/menu ouvert dessous. Elle remonte 0,9 s après, sans se presser.
    component Rev: Item {
        id: rv
        property bool edge: false
        property bool keep: false
        property bool open: false
        readonly property bool hold: edge || keep
        onEdgeChanged: if (edge && !open) dwell.restart(); else dwell.stop()
        onKeepChanged: if (keep) open = true
        onHoldChanged: if (hold) leave.stop(); else leave.restart()
        Timer { id: dwell; interval: 120; onTriggered: if (rv.edge) rv.open = true }   // 120 ms : rapide, sans sortir à chaque passage de souris
        Timer { id: leave; interval: 900; onTriggered: if (!rv.hold) rv.open = false }
    }
    Rev { id: revL; edge: zL.hovered && !bar.hidden; keep: !bar.hidden && (Config.keepL && bar.mayStay || hl.hovered || bar.forced || (panel.visible && bar.panelSide === "l")) }
    Rev { id: revC; edge: zC.hovered && !bar.hidden; keep: !bar.hidden && (Config.keepC && bar.mayStay || clock.hovered || clock.wants || bar.forced || (panel.visible && bar.panelSide === "c")) }
    Rev { id: revR; edge: zR.hovered && !bar.hidden; keep: !bar.hidden && (Config.keepR && bar.mayStay || hr.hovered || bar.forced || trayMenu.visible || (panel.visible && bar.panelSide === "r")) }
    function off(r) { return (r.open && !hidden) ? 0 : -70 - (r === revC ? clock.height - 46 : 0) }
    property real offL: off(revL); Behavior on offL { NumberAnimation { duration: Motion.slow * 0.75; easing.type: Easing.InOutCubic } }
    property real offC: off(revC); Behavior on offC { NumberAnimation { duration: Motion.normal; easing.type: Easing.InOutCubic } }
    property real offR: off(revR); Behavior on offR { NumberAnimation { duration: Motion.normal; easing.type: Easing.InOutCubic } }

    // vérification avec KWin : si la souris n'est plus en haut, tout remonte (une sortie très rapide peut
    // ne pas être signalée à la fenêtre)
    readonly property bool byMouse: hl.hovered || hr.hovered || clock.hovered
    property bool ghost: false
    Timer { interval: 1500; repeat: true; running: bar.byMouse; onTriggered: Bridge.askCursor() }
    Connections { target: Bridge; function onCursorAt(x, y, w, h, o) { if (bar.byMouse && (y > 150 || (o && bar.screen && bar.screen.name && o !== bar.screen.name))) { revL.open = Config.keepL && bar.mayStay; revC.open = Config.keepC && bar.mayStay; revR.open = Config.keepR && bar.mayStay } } }

    // bandes du bord : l'écran est partagé en trois, chaque morceau appelle la pastille en dessous
    readonly property real cutL: Math.round((left.x + left.width + clock.x) / 2)
    readonly property real cutR: Math.round((clock.x + clock.width + right.x) / 2)
    Item { x: 0; y: 0; width: bar.cutL; height: revL.open ? 10 : 3; HoverHandler { id: zL } }
    Item { x: bar.cutL; y: 0; width: bar.cutR - bar.cutL; height: revC.open ? 10 : 3; HoverHandler { id: zC } }
    Item { x: bar.cutR; y: 0; width: bar.width - bar.cutR; height: revR.open ? 10 : 3; HoverHandler { id: zR } }

    // pendant un jeu, un rappel de prière s'affiche mais les clics continuent d'aller au jeu
    readonly property bool through: hidden || (Bridge.gameFullscreen && !ShellState.ccOpen)
    mask: Region {
        Region { x: 0; y: 0; width: bar.through ? 0 : bar.cutL; height: revL.open ? 10 : 3 }
        Region { x: bar.cutL; y: 0; width: bar.through ? 0 : bar.cutR - bar.cutL; height: revC.open ? 10 : 3 }
        Region { x: bar.cutR; y: 0; width: bar.through ? 0 : bar.width - bar.cutR; height: revR.open ? 10 : 3 }
        Region { item: bar.through || !revL.open ? null : left }
        Region { item: bar.through || !revC.open ? null : clock }
        Region { item: bar.through || !revR.open ? null : right }
    }

    readonly property var t: Theme.t
    readonly property real pr: Math.min(t.radius, 21)

    Tip { id: tipper; gap: 10; mute: trayMenu.visible || !!trayMenu.pendItem }     // pas de bulle pendant qu'un menu s'ouvre : elle le ferait refermer
    PillPanel { id: panel }
    property string panelSide: ""
    function openPanel(item, kind, side) { tipper.hide(item); panelSide = side; panel.openFor(item, kind) }
    property real deskAcc: 0
    function wheelDesk(dy) {
        deskAcc += dy; if (Math.abs(deskAcc) < 120 && Math.abs(dy) >= 120) deskAcc = dy
        if (Math.abs(deskAcc) < 120) return
        const up = deskAcc > 0; deskAcc = 0
        const ds = Bridge.desktops, i = ds.findIndex(d => d.id === Bridge.currentDesktop)
        const j = Math.max(0, Math.min(ds.length - 1, i + (up ? -1 : 1)))
        if (ds.length > 1 && j !== i) Bridge.setDesktop(ds[j].id)
    }
    function kcm(name) { panel.close(); ShellState.openCmd("systemsettings " + name) }

    component Pill: Glass { height: 46; radius: Theme.rp }
    function closePanels() { panel.close(); trayMenu.cancel(); trayMenu.visible = false }
    property real volAcc: 0
    function stepVolume(dy) {
        volAcc += dy; if (Math.abs(volAcc) < 120 && Math.abs(dy) >= 120) volAcc = dy
        if (Math.abs(volAcc) < 120) return
        const up = volAcc > 0; volAcc = 0
        const c = Math.round(Audio.volume * 100)
        Audio.setVolume(Math.max(0, Math.min(100, up ? (Math.floor(c / 5) + 1) * 5 : (Math.ceil(c / 5) - 1) * 5)) / 100)
    }

    SoftShadow { target: left; visible: bar.offL > -60 }
    SoftShadow { target: clock; visible: bar.offC > -60 }
    SoftShadow { target: right; visible: bar.offR > -60 }

    // ------------------------------------------------ gauche : lanceur, bureaux virtuels
    Pill {
        id: left
        x: 14
        y: 12 + bar.offL
        HoverHandler { id: hl }
        width: lrow.width + 16
        // molette n'importe où sur la pastille (boutons compris) : bureau précédent / suivant
        WheelHandler { onWheel: (w) => bar.wheelDesk(w.angleDelta.y) }
        Row {
            id: lrow
            x: 6; anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            BarButton {
                icon: ""; tipper: tipper; implicitWidth: 35; implicitHeight: 35
                Emblem { id: emb; anchors.centerIn: parent; size: 25; rotation: parent.hov ? 30 : 0; scale: parent.hov ? 1.12 : 1
                    Behavior on rotation { NumberAnimation { duration: Motion.slow; easing.type: Easing.OutBack } }
                    Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } } }
                tip: Config.tr("Lanceur (Meta) · clic droit : configuration du système", "Launcher (Meta) · right-click: system settings")
                onClicked: { panel.close(); Bridge.launcherRequested() }
                onRightClicked: ShellState.openCmd("systemsettings")
                onWheel: (dy) => bar.wheelDesk(dy)
            }
            Repeater {
                model: Bridge.desktops
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool cur: Bridge.currentDesktop === modelData.id
                    width: cur ? 38 : 17; height: 35; color: "transparent"
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on width { NumberAnimation { duration: Motion.slow; easing.type: Easing.OutBack } }
                    Rectangle {   // un point, ou une gélule numérotée pour le bureau affiché
                        anchors.centerIn: parent; width: parent.cur ? 34 : 10; height: parent.cur ? 22 : 10; radius: height / 2
                        color: parent.cur ? Theme.acc : dma.containsMouse ? bar.t.mu : bar.t.line
                        Behavior on width { NumberAnimation { duration: Motion.slow; easing.type: Easing.OutBack } }
                        Behavior on height { NumberAnimation { duration: Motion.fast } }
                        Behavior on color { ColorAnimation { duration: Motion.fast } }
                    }
                    Text {
                        visible: parent.cur
                        anchors.centerIn: parent
                        text: index + 1
                        font.family: bar.t.fontBody; font.pixelSize: 13; font.weight: Font.ExtraBold
                        color: bar.t.af
                    }
                    MouseArea {
                        id: dma
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onEntered: tipper.show(parent, (modelData.name || (Config.tr("Bureau ", "Desktop ") + (index + 1))) + Config.tr(" · clic droit : renommer, supprimer", " · right-click: rename, delete"))
                        onExited: tipper.hide(parent)
                        onWheel: (w) => bar.wheelDesk(w.angleDelta.y)
                        onClicked: (m) => {
                            tipper.hide(parent)
                            if (m.button === Qt.RightButton) { panel.desk = modelData; bar.openPanel(parent, "desktop", "l") }
                            else { panel.close(); Bridge.setDesktop(modelData.id) }
                        }
                    }
                }
            }
            BarButton {   // nouveau bureau (et on y va)
                id: bAdd
                icon: "plus"; tipper: tipper; implicitWidth: hl.hovered ? 28 : 0; opacity: hl.hovered ? 1 : 0; visible: implicitWidth > 1
                Behavior on implicitWidth { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
                tip: Config.tr("Nouveau bureau · molette : changer de bureau (Meta+Ctrl+← →)", "New desktop · wheel: switch desktop (Meta+Ctrl+← →)")
                onClicked: { panel.close(); Bridge.addDesktop() }
                onRightClicked: bar.kcm("kcm_kwin_virtualdesktops")
                onWheel: (dy) => bar.wheelDesk(dy)
            }
            Rectangle { width: 1; height: 18; color: bar.t.track; anchors.verticalCenter: parent.verticalCenter }
            Text {   // l'appli devant
                readonly property var w: ShellState.activeWin
                readonly property var e: w ? DesktopEntries.byId(w.appId) || DesktopEntries.heuristicLookup(w.appId || w.cls || "") : null
                text: e ? e.name : w ? (w.cls || w.title || "") : Config.tr("Bureau", "Desktop")
                width: Math.min(implicitWidth, 190); elide: Text.ElideRight; leftPadding: 7; rightPadding: 6
                anchors.verticalCenter: parent.verticalCenter; color: bar.t.mu; font.family: bar.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold
            }
        }
    }

    // ------------------------------------------------ milieu : l'heure, ouvre le centre de contrôle
    Isle { id: clock; bar: bar; main: bar.modelData === Quickshell.screens[0]; x: Math.round((bar.width - width) / 2); y: 12 + bar.offC }

    // ------------------------------------------------ droite : musique, réseau, son, langue, recherche, notifications, applis de fond
    readonly property var player: Media.playing ? Media.player : null
    PwObjectTracker { objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : [] }

    Pill {
        id: right
        x: bar.width - width - 14
        y: 12 + bar.offR
        HoverHandler { id: hr }
        width: rrow.width + 14
        Row {
            id: rrow
            x: 7; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            BarButton { id: bMed; visible: !!Media.player; icon: "music"; tipper: tipper
                tip: (Media.player ? (Media.player.trackTitle || Media.player.identity) : "") + Config.tr(" · clic droit : ouvrir le lecteur", " · right-click: open player")
                onClicked: bar.openPanel(bMed, "media", "r")
                onRightClicked: { panel.close(); if (Media.player && Media.player.canRaise) Media.player.raise() } }
            BarButton { id: bWifi; icon: "wifi"; tipper: tipper; tip: Config.tr("Réseau · clic droit : réglages", "Network · right-click: settings")
                onClicked: bar.openPanel(bWifi, "wifi", "r")
                onRightClicked: bar.kcm("kcm_networkmanagement") }
            BarButton {
                id: bVol
                icon: Audio.muted ? "volx" : "vol"
                tipper: tipper
                tip: Config.tr("Son ", "Sound ") + Math.round(Audio.volume * 100) + Config.tr(" % · molette : volume · clic droit : réglages", " % · wheel: volume · right-click: settings")
                onClicked: bar.openPanel(bVol, "sound", "r")
                onRightClicked: bar.kcm("kcm_pulseaudio")
                onWheel: (dy) => bar.stepVolume(dy)
                Shape {   // anneau du volume autour du bouton
                    anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeColor: bar.t.track; strokeWidth: 2.4; fillColor: "transparent"; PathAngleArc { centerX: bVol.width / 2; centerY: bVol.height / 2; radiusX: 14.6; radiusY: 14.6; startAngle: 0; sweepAngle: 360 } }
                    ShapePath { strokeColor: Audio.muted ? "transparent" : Theme.acc; strokeWidth: 2.4; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: bVol.width / 2; centerY: bVol.height / 2; radiusX: 14.6; radiusY: 14.6; startAngle: -90; sweepAngle: Math.max(0.5, 360 * Math.min(1, Audio.volume)) } } }
            }
            BarButton { icon: "monitor"; tipper: tipper; tip: Config.tr("Coup d'œil au bureau (Meta+D) · re-cliquer pour revenir · clic droit : écrans", "Peek at desktop (Meta+D) · click again to restore · right-click: displays")
                onClicked: { panel.close(); ShellState.ccOpen = false; ShellState.toggleDesktop() }
                onRightClicked: bar.kcm("kcm_kscreen") }
            BarButton {
                id: bell
                icon: Notifs.dnd ? "belloff" : "bell"; tipper: tipper
                tip: (Notifs.dnd ? Config.tr("Ne pas déranger", "Do not disturb") : Config.tr("Notifications", "Notifications")) + Config.tr(" · clic droit : réglages", " · right-click: settings")
                onClicked: bar.openPanel(bell, "notifs", "r")
                onRightClicked: bar.kcm("kcm_notifications")
                Rectangle {
                    visible: Notifs.unread > 0 && !Notifs.dnd
                    x: 18; y: 1
                    width: Math.max(15, nt.implicitWidth + 8); height: 15; radius: 8
                    color: Theme.acc
                    Text { id: nt; anchors.centerIn: parent; text: Notifs.unread > 9 ? "9+" : Notifs.unread; color: bar.t.af; font.pixelSize: 10; font.weight: Font.ExtraBold; font.family: bar.t.fontBody }
                }
            }
            // applis qui tournent en fond (Discord, Steam...) : dans la pastille, comme le reste
            Rectangle { visible: trayRep.count > 0; width: 1; height: 18; color: bar.t.track; anchors.verticalCenter: parent.verticalCenter }
            Item { visible: trayRep.count > 0; width: 4; height: 1 }
            Repeater {
                id: trayRep
                model: SystemTray.items
                delegate: Rectangle {
                    id: ti
                    required property var modelData
                    width: 30; height: 30; radius: 15
                    anchors.verticalCenter: parent.verticalCenter
                    color: tma.containsMouse || trayMenu.pendItem === ti ? bar.t.track : "transparent"
                    IconImage { anchors.centerIn: parent; implicitSize: 18; source: ti.modelData.icon }
                    MouseArea {
                        id: tma
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onEntered: { trayMenu.prepare(ti.modelData); tipper.show(ti, ti.modelData.tooltipTitle || ti.modelData.title || ti.modelData.id) }
                        onExited: { trayMenu.release(); tipper.hide(ti) }
                        onClicked: (m) => {
                            tipper.hide(ti)
                            if (m.button === Qt.RightButton || (m.button === Qt.LeftButton && ti.modelData.onlyMenu)) {
                                panel.close(); trayMenu.openFor(ti, ti.modelData)
                            } else {
                                ShellState.ccOpen = false; panel.close()
                                if (m.button === Qt.MiddleButton) ti.modelData.secondaryActivate(); else ti.modelData.activate()
                            }
                        }
                        onWheel: (w) => ti.modelData.scroll(w.angleDelta.y, false)
                    }
                }
            }
        }
    }
    TrayMenu { id: trayMenu }
    Connections { target: ShellState; function onHideAllRequested() { panel.close(); trayMenu.cancel(); trayMenu.visible = false } }
}
