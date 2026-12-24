// Écran Quitter : verrouiller, veille, fermer la session, redémarrer, éteindre. Un deuxième clic : tout de suite.
// Le clavier marche aussi (flèches et Entrée, ou L V D R E), sans l'afficher.
// Le choix fait, un compte à rebours laisse le temps de changer d'avis (Réglages > Verrouillage).
// Si quelque chose bloquerait (travail non enregistré, mise à jour...), on le dit avant, sans rien
// fermer, et rien ne part tout seul : il faut cliquer sur « quand même ».
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import "components"

PanelWindow {
    id: q
    required property var modelData
    screen: modelData
    readonly property bool on: !!ShellState.leaving
    visible: on || stage.opacity > 0.01
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-quitter"
    WlrLayershell.keyboardFocus: on && primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    readonly property var t: Theme.t
    readonly property bool primary: modelData === Quickshell.screens[0]
    readonly property string kind: ShellState.leaving ? ShellState.leaving.kind : ""
    readonly property var items: ShellState.leaveItems
    // texte clair ou foncé selon le fond d'écran, comme l'heure du bureau
    readonly property color ink: t.clockTx || t.tx
    readonly property bool lightInk: ink.r * 0.3 + ink.g * 0.59 + ink.b * 0.11 > 0.5
    readonly property var list: [["lock", "lock", Config.tr("Verrouiller", "Lock"), "L"], ["sleep", "moon", Config.tr("Veille", "Sleep"), Config.tr("V", "S")], ["logout", "logout", Config.tr("Fermer la session", "Log out"), Config.tr("D", "O")],
        ["restart", "restart", Config.tr("Redémarrer", "Restart"), "R"], ["power", "power", Config.tr("Éteindre", "Shut down"), Config.tr("E", "D")]]
    property int sel: 4
    readonly property bool held: kind !== "" && ShellState.leaveKnown && items.length > 0     // on attend ton choix
    property real left: 0                                          // secondes restantes
    readonly property bool counting: count.running

    onOnChanged: { count.stop(); sel = 4; if (on) { const i = list.findIndex(x => x[0] === kind); if (i >= 0) sel = i; start(); keysItem.forceActiveFocus() } }
    onKindChanged: { since = Date.now(); if (on) start() }
    Connections { target: ShellState; function onLeaveKnownChanged() { if (ShellState.leaveKnown) { if (ShellState.leaveItems.length) q.since = Date.now(); q.start() } } }
    // le compte à rebours ne part que si la vérification est finie et que rien ne bloque
    function start() {
        count.stop()
        if (!on || !primary || !kind || !ShellState.leaveKnown || items.length) return
        if (Config.quitDelay <= 0) { ShellState.runSession(kind); return }
        left = Config.quitDelay; count.from = Config.quitDelay; count.duration = Config.quitDelay * 1000; count.restart()
    }
    NumberAnimation { id: count; target: q; property: "left"; to: 0; onFinished: if (q.on) ShellState.runSession(q.kind) }
    // un deuxième clic sur le cercle choisi = « Tout de suite » (un double-clic nerveux ne compte pas)
    property double since: 0
    function again() { if (ShellState.leaveKnown && Date.now() - since > 600) ShellState.runSession(kind) }
    function stay() { count.stop(); ShellState.leaving = null }
    function pick(k) {
        if (k === "lock" || k === "sleep") { stay(); ShellState.leave(k); return }
        sel = list.findIndex(x => x[0] === k)
        ShellState.leaving = { kind: k }
    }

    Item {
        id: stage
        anchors.fill: parent
        opacity: q.on ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
        // le fond d'écran déjà flouté (celui de l'écran de chargement) : l'heure et les fenêtres ne se devinent plus
        Rectangle { anchors.fill: parent; color: q.t.bg }
        Image { anchors.fill: parent; anchors.margins: -20; fillMode: Image.PreserveAspectCrop; smooth: true; source: "file://" + Quickshell.env("HOME") + "/.local/share/plasma/look-and-feel/com.framana.ambiances." + Theme.id + "/contents/splash/fond.jpg" }
        Rectangle { anchors.fill: parent; color: q.lightInk ? Qt.rgba(0.03, 0.03, 0.055, Theme.isDark ? 0.62 : 0.36) : Qt.rgba(1, 1, 1, 0.32) }
        MouseArea { anchors.fill: parent; onClicked: q.stay() }
        Item { id: keysItem; focus: q.on
            Keys.onPressed: (e) => {
                e.accepted = true
                if (e.key === Qt.Key_Escape) { q.stay(); return }
                const enter = e.key === Qt.Key_Return || e.key === Qt.Key_Enter
                if (q.kind) { if (enter && ShellState.leaveKnown) ShellState.runSession(q.kind); return }
                if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) q.sel = (q.sel + 1) % 5
                else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) q.sel = (q.sel + 4) % 5
                else if (enter || e.key === Qt.Key_Space) q.pick(q.list[q.sel][0])
                else { const x = q.list.find(x => x[3] === e.text.toUpperCase()); if (x) q.pick(x[0]) }
            } }
        component Txt: Text { color: q.t.tx; font.family: q.t.fontBody; font.pixelSize: 15; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText }

        Column {
            visible: q.primary; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.19; spacing: 10
            Text { anchors.horizontalCenter: parent.horizontalCenter; color: q.ink; font.family: q.t.fontDisplay; font.pixelSize: 58; font.weight: q.t.clockWeight || Font.Bold
                text: ({ logout: Config.tr("Ta session se ferme", "Logging out"), restart: Config.tr("Redémarrage", "Restarting"), power: Config.tr("Extinction", "Shutting down"), sleep: Config.tr("Mise en veille", "Going to sleep") })[q.kind] || Config.tr("Tu pars ?", "Leaving?") }
            Text { anchors.horizontalCenter: parent.horizontalCenter; color: q.t.clockMu || q.t.mu; font.family: q.t.fontBody; font.pixelSize: 18; font.weight: Font.DemiBold; font.features: ({ "tnum": 1 })
                text: q.counting ? Config.tr("Dans ", "In ") + Math.ceil(q.left) + Config.tr(" s. Clique encore pour y aller tout de suite.", " s. Click again to go right now.")
                    : q.held ? Config.tr("Rien n'a été fermé. Enregistre ton travail, ou continue quand même.", "Nothing was closed. Save your work, or continue anyway.")
                    : Qt.formatTime(Info.now, Config.use12h ? "h:mm AP" : "HH:mm") + (Info.uptime ? Config.tr(", allumé depuis ", ", up for ") + Info.uptime : "") }
        }

        Row {
            visible: q.primary; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.4; spacing: 26
            Repeater { model: q.list
                delegate: Item { id: b; required property var modelData; required property int index
                    readonly property bool hot: q.kind ? q.kind === modelData[0] : q.sel === index
                    width: 150; height: 200; opacity: q.kind && !hot ? 0.28 : 1
                    Behavior on opacity { NumberAnimation { duration: Motion.normal } }
                    Glass { id: disc; width: 110; height: 110; radius: 55; anchors.horizontalCenter: parent.horizontalCenter; y: bm.containsMouse && !q.kind ? -6 : 0; scale: bm.containsMouse && !q.kind ? 1.05 : 1
                        Behavior on y { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } } Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } }
                        Rectangle { anchors.fill: parent; radius: 55; color: Theme.acc; opacity: b.hot ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Motion.fast } } }
                        Icon { anchors.centerIn: parent; name: b.modelData[1]; size: 38; color: b.hot ? q.t.af : q.t.tx }
                        Shape { visible: b.hot && q.counting; anchors.centerIn: parent; width: 132; height: 132; preferredRendererType: Shape.CurveRenderer
                            ShapePath { strokeColor: q.ink; strokeWidth: 4; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                                PathAngleArc { centerX: 66; centerY: 66; radiusX: 63; radiusY: 63; startAngle: -90; sweepAngle: 360 * q.left / Math.max(1, Config.quitDelay) } } } }
                    Txt { y: 126; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: b.modelData[2]; font.pixelSize: 16; color: q.ink }
                    MouseArea { id: bm; anchors.fill: parent; hoverEnabled: true; enabled: !q.kind || b.hot; cursorShape: Qt.PointingHandCursor; onPositionChanged: if (!q.kind) q.sel = b.index; onClicked: { if (q.kind) q.again(); else q.pick(b.modelData[0]) } }
                } }
        }

        Column {   // ce qui bloquerait
            visible: q.primary && q.items.length > 0; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.655; spacing: 8
            Repeater { model: q.items.slice(0, 3)
                delegate: Glass { id: it; required property var modelData; width: 470; height: 62; radius: Theme.rc
                    Image { x: 16; width: 36; height: 36; sourceSize.width: 72; sourceSize.height: 72; anchors.verticalCenter: parent.verticalCenter; source: Quickshell.iconPath(String(it.modelData.icon || "").toLowerCase(), "application-x-executable") }
                    Column { x: 66; width: parent.width - x - (see.visible ? 92 : 16); anchors.verticalCenter: parent.verticalCenter; spacing: 1
                        Txt { width: parent.width; text: it.modelData.app } Txt { width: parent.width; text: it.modelData.why; font.pixelSize: 13; font.weight: Font.Medium; color: q.t.mu } }
                    Rectangle { id: see; visible: !!it.modelData.win; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; width: 66; height: 36; radius: Theme.rc - 4; color: sm.containsMouse ? q.t.track : q.t.surf
                        Txt { anchors.centerIn: parent; text: Config.tr("Voir", "Show"); font.pixelSize: 14 }
                        MouseArea { id: sm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { q.stay(); Bridge.activate(it.modelData.win) } } } } }
            Txt { visible: q.items.length > 3; anchors.horizontalCenter: parent.horizontalCenter; color: q.ink; text: Config.tr("et ", "and ") + (q.items.length - 3) + Config.tr(" autres", " more") }
        }

        component Btn: Rectangle { id: bt; property string text; property bool strong: false; signal clicked()
            width: bx.implicitWidth + 48; height: 46; radius: 23; color: strong ? Theme.acc : Theme.glass; scale: bma.containsMouse ? 1.04 : 1; Behavior on scale { NumberAnimation { duration: Motion.fast } }
            Txt { id: bx; anchors.centerIn: parent; text: bt.text; color: bt.strong ? q.t.af : q.t.tx }
            MouseArea { id: bma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bt.clicked() } }
        Row { visible: q.primary; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.875; spacing: 10
            Btn { text: q.kind ? Config.tr("Annuler", "Cancel") : Config.tr("Rester", "Stay"); onClicked: q.stay() }
            Btn { visible: !!q.kind; strong: true; text: q.held ? Config.tr("Continuer quand même", "Continue anyway") : Config.tr("Tout de suite", "Right now"); onClicked: ShellState.runSession(q.kind) } }
    }
}
