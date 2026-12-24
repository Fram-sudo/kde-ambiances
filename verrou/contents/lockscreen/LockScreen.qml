// Écran verrouillé des ambiances. Le mot de passe est vérifié par KDE (authenticator) : ici, on ne fait que
// le demander. Si ce fichier ne se charge pas, KDE affiche tout seul son écran de secours.
// Ce que la coque veut bien montrer (couleurs, météo, notifications) vient de ~/.config/ambiances/Etat.qml.
// À la pose, l'installeur ajoute ici DesktopClock.qml, Icons.js et Ambiances.js, repris du reste du thème.
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtCore
import "Ambiances.js" as Amb

Item {
    id: root
    // propriétés que KDE cherche
    property bool viewVisible: false
    property bool locked: true
    property string notification
    signal clearPassword()
    implicitWidth: 1280; implicitHeight: 720

    // ------------------------------------------------------------------ ce que dit la coque
    readonly property string conf: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation).toString()
    readonly property string share: StandardPaths.writableLocation(StandardPaths.GenericDataLocation).toString()
    property var d: ({})
    property string last: ""
    readonly property string amb: d.id || "lofi"
    readonly property var base: Amb.byId(amb)
    readonly property var t: Object.assign({ at: base.acc }, base, d.t || {})
    readonly property bool fr: d.fr !== undefined ? d.fr : Qt.locale().name.indexOf("fr") === 0
    function tr(a, b) { return fr ? a : b }
    function read() {
        const c = Qt.createComponent(conf + "/ambiances/Etat.qml?v=" + Date.now())
        if (c.status !== Component.Ready) return
        const o = c.createObject(root); if (!o) return
        const s = JSON.stringify(o.d); if (s !== last) { last = s; root.d = o.d }     // rien de neuf : on ne redessine rien
        o.destroy()
    }
    Timer { interval: 20000; repeat: true; running: true; onTriggered: root.read() }
    Component.onCompleted: { read(); appear.start() }
    readonly property string userName: (typeof kscreenlocker_userName !== "undefined" && kscreenlocker_userName) || ""
    readonly property string userImage: (typeof kscreenlocker_userImage !== "undefined" && kscreenlocker_userImage) || ""
    readonly property string who: d.name || userName.split(" ")[0]
    // l'heure est posée sur l'image, la même en version claire et sombre : elle garde les couleurs de la version claire
    readonly property color ink: base.clockTx || base.tx
    readonly property bool lightInk: ink.r * 0.3 + ink.g * 0.59 + ink.b * 0.11 > 0.5
    readonly property color glass: Qt.rgba(Qt.color(t.bg).r, Qt.color(t.bg).g, Qt.color(t.bg).b, 0.88)
    readonly property real k: height / 1080

    // ------------------------------------------------------------------ mot de passe
    readonly property var auth: typeof authenticator !== "undefined" ? authenticator : null
    property bool asking: false         // le champ est affiché
    property string msg: ""
    property bool bad: false
    property bool opened: false
    property string pending: ""
    property bool free: false           // compte sans mot de passe : un clic suffit
    function ask() { if (opened) return; if (!asking) { asking = true; msg = ""; bad = false; read() } if (auth) auth.startAuthenticating(); pw.forceActiveFocus(); rest.restart() }
    function sleepUi() { asking = false; pw.text = ""; msg = ""; bad = false; armed = ""; if (auth && !auth.unlocked) auth.stopAuthenticating() }
    function submit() {
        if (opened || !auth) return
        if (free) { open(); return }
        bad = false; msg = ""
        if (auth.pamTimeout) pending = pw.text; else auth.respond(pw.text)
    }
    function open() { opened = true; leave.start(); quit.start() }
    // KDE garde l'authentification prête tant que le champ est affiché
    Timer { interval: 1000; repeat: true; running: root.asking && !root.opened && !!root.auth && !root.auth.unlocked; onTriggered: root.auth.startAuthenticating() }
    Timer { id: rest; interval: 12000; onTriggered: if (pw.text.length) restart(); else root.sleepUi() }
    Timer { id: quit; interval: 620; onTriggered: Qt.quit() }
    Connections {
        target: root.auth
        ignoreUnknownSignals: true
        function onFailed(kind) {
            if (kind !== undefined && kind != 0) return        // empreinte ou carte : ça continue en parallèle
            pw.text = ""; root.bad = true; root.msg = root.tr("Ce n'est pas le bon mot de passe", "That's not the right password")
            shake.restart(); root.auth.startAuthenticating(); pw.forceActiveFocus()
        }
        function onSucceeded() {
            root.auth.stopAuthenticating()
            if (root.auth.hadPrompt === false) { root.free = true; root.msg = root.tr("Appuie sur Entrée pour ouvrir", "Press Enter to open") } else root.open()
        }
        function onInfoMessageChanged() { if (root.auth.infoMessage) root.msg = root.auth.infoMessage }
        function onErrorMessageChanged() { if (root.auth.errorMessage) root.msg = root.auth.errorMessage }
        function onPamTimeoutChanged() { if (!root.auth.pamTimeout && root.pending) { root.auth.respond(root.pending); root.pending = "" } }
    }
    onClearPassword: pw.text = ""

    // ------------------------------------------------------------------ le fond : image de l'ambiance, un léger mouvement
    Item {
        id: scene
        anchors.fill: parent; clip: true
        Rectangle { anchors.fill: parent; color: root.t.bg }
        Image {
            id: wall
            anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: false; smooth: true
            sourceSize.width: Math.ceil(width * Screen.devicePixelRatio); source: root.share + "/wallpapers/Ambiances/ambiance-" + root.amb + ".jpg"
            SequentialAnimation on scale { running: root.animated; paused: running && !root.moving; loops: Animation.Infinite
                NumberAnimation { from: 1; to: 1.035; duration: 26000; easing.type: Easing.InOutSine } NumberAnimation { from: 1.035; to: 1; duration: 26000; easing.type: Easing.InOutSine } }
        }
        Poussiere { anchors.fill: parent; amb: root.amb; color: root.t.at; running: root.animated; still: !root.moving; k: root.k }
    }
    readonly property bool animated: root.d.wall !== "fixe" && !root.d.reduced
    readonly property bool moving: animated && !blurred.full     // continue pendant le fondu, et reprend où c'était
    // quand on tape le mot de passe : le même fond, déjà flouté (celui de l'écran de chargement)
    Item { id: blurred; readonly property bool full: opacity > 0.99; anchors.fill: parent; opacity: root.asking && !root.opened ? 1 : 0; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: 480; easing.type: Easing.InOutQuad } }
        Image { anchors.fill: parent; anchors.margins: -20; fillMode: Image.PreserveAspectCrop; smooth: true; source: root.share + "/plasma/look-and-feel/com.framana.ambiances." + root.amb + "/contents/splash/fond.jpg" }
        Rectangle { anchors.fill: parent; color: root.lightInk ? Qt.rgba(0.03, 0.03, 0.055, 0.34) : Qt.rgba(1, 1, 1, 0.3) } }

    MouseArea {
        id: mouse
        anchors.fill: parent; hoverEnabled: true
        cursorShape: root.asking ? Qt.ArrowCursor : Qt.BlankCursor
        property point p: Qt.point(-1, -1)
        onPositionChanged: (m) => { if (p.x >= 0 && !root.asking && Math.abs(m.x - p.x) + Math.abs(m.y - p.y) > 60) { cursorShape = Qt.ArrowCursor } if (p.x < 0) p = Qt.point(m.x, m.y); if (root.asking) rest.restart() }
        onClicked: { if (root.asking) root.sleepUi(); else root.ask() }
    }

    // ------------------------------------------------------------------ heure et date, celles du bureau
    DesktopClock {
        id: clock
        // la taille change vraiment (au lieu d'agrandir l'image du texte) : toujours net
        property real zoom: root.asking ? 0.62 : 1.12
        t: root.base; k: root.height / 900 * zoom; use12h: !!root.d.h12; lang: root.fr ? "fr_FR" : "en_GB"
        x: Math.round((parent.width - width) / 2); y: parent.height * (root.asking ? 0.075 : 0.24)
        Behavior on y { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } } Behavior on zoom { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }
    }

    component Txt: Text { color: root.t.tx; font.family: root.t.fontBody; font.pixelSize: 15; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText; maximumLineCount: 1 }
    component Verre: Rectangle { color: root.glass; radius: Math.min(root.t.radius, 26); border.width: 1; border.color: root.t.light ? "#66ffffff" : "#1fffffff" }

    // ------------------------------------------------------------------ musique, notifications, météo
    Column {
        id: info
        anchors.horizontalCenter: parent.horizontalCenter; spacing: 12
        y: root.asking ? parent.height * 0.79 : Math.max(clock.y + clock.height + 34, parent.height * 0.475)
        Behavior on y { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }
        Row { spacing: 12; anchors.horizontalCenter: parent.horizontalCenter
            Loader { source: root.d.music === false ? "" : "Musique.qml"; visible: item && item.shown; onLoaded: item.look = root }
            Verre { visible: (root.d.count || 0) > 0 && !(root.d.notifs || []).length; width: nr.width + 36; height: 70
                Row { id: nr; x: 18; anchors.verticalCenter: parent.verticalCenter; spacing: 13
                    Row { spacing: -10; anchors.verticalCenter: parent.verticalCenter; Repeater { model: root.d.icons || []; delegate: Appli { required property string modelData; name: modelData; size: 32 } } }
                    Column { anchors.verticalCenter: parent.verticalCenter; Txt { text: (root.d.count || 0) + (root.d.count > 1 ? " notifications" : " notification") } Txt { text: root.tr("Contenu caché", "Content hidden"); font.pixelSize: 13; font.weight: Font.Medium; color: root.t.mu } } } }
            Verre { visible: !!root.d.weather; width: wr.width + 36; height: 70
                Row { id: wr; x: 18; anchors.verticalCenter: parent.verticalCenter; spacing: 12
                    Trait { name: root.d.weather ? root.d.weather.icon : "sun"; size: 27; color: root.t.at; anchors.verticalCenter: parent.verticalCenter }
                    Column { anchors.verticalCenter: parent.verticalCenter; Txt { text: root.d.weather ? root.d.weather.t + " °C" : "" } Txt { text: root.d.weather ? root.d.weather.city : ""; font.pixelSize: 13; font.weight: Font.Medium; color: root.t.mu } } } } }
        Column { visible: !root.asking && (root.d.notifs || []).length > 0; spacing: 8; anchors.horizontalCenter: parent.horizontalCenter
            Repeater { model: root.d.notifs || []
                delegate: Verre { required property var modelData; width: 460; height: 70
                    Appli { x: 16; anchors.verticalCenter: parent.verticalCenter; name: modelData.icon; size: 36 }
                    Column { x: 66; width: parent.width - 84; anchors.verticalCenter: parent.verticalCenter; Txt { width: parent.width; text: modelData.title || modelData.app } Txt { width: parent.width; text: modelData.body; font.pixelSize: 13; font.weight: Font.Medium; color: root.t.mu } } } } }
    }
    Verre { opacity: root.asking ? 0 : 1; Behavior on opacity { NumberAnimation { duration: 250 } } anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - 72; width: hint.width + 36; height: 38; radius: 19
        Txt { id: hint; anchors.centerIn: parent; text: root.tr("Appuie sur une touche", "Press any key"); font.pixelSize: 14 } }

    // ------------------------------------------------------------------ la carte du mot de passe
    Verre {
        id: card
        width: 420; height: cc.height + 60; radius: Math.min(root.t.radius + 8, 34)
        x: (parent.width - width) / 2 + shift; y: parent.height * 0.52 - height / 2 + (root.asking ? 0 : 40)
        property real shift: 0
        opacity: root.asking && !root.opened ? 1 : 0; visible: opacity > 0; scale: root.opened ? 1.12 : root.asking ? 1 : 0.94
        Behavior on opacity { NumberAnimation { duration: 280 } } Behavior on scale { NumberAnimation { duration: 380; easing.type: Easing.OutBack } } Behavior on y { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
        SequentialAnimation { id: shake; NumberAnimation { target: card; property: "shift"; to: -14; duration: 70 } NumberAnimation { target: card; property: "shift"; to: 11; duration: 80 } NumberAnimation { target: card; property: "shift"; to: -7; duration: 80 } NumberAnimation { target: card; property: "shift"; to: 4; duration: 80 } NumberAnimation { target: card; property: "shift"; to: 0; duration: 80 } }
        MouseArea { anchors.fill: parent; onClicked: pw.forceActiveFocus() }
        Column {
            id: cc
            x: 34; y: 34; width: parent.width - 68; spacing: 16
            Item { width: 112; height: 112; anchors.horizontalCenter: parent.horizontalCenter
                Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeColor: root.t.track; strokeWidth: 4; fillColor: "transparent"; PathAngleArc { centerX: 56; centerY: 56; radiusX: 53; radiusY: 53; startAngle: 0; sweepAngle: 360 } }
                    ShapePath { strokeColor: root.opened || pw.text.length ? root.t.acc : "transparent"; strokeWidth: 4; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 56; centerY: 56; radiusX: 53; radiusY: 53; startAngle: -90; sweepAngle: ring.v } } }
                Item { id: ring; property real v: root.opened ? 360 : Math.min(300, pw.text.length * 24); Behavior on v { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } } }
                Rectangle { anchors.centerIn: parent; width: 92; height: 92; radius: 46; color: root.t.acc
                    Txt { anchors.centerIn: parent; visible: face.status !== Image.Ready; text: (root.who || "?").charAt(0).toUpperCase(); font.pixelSize: 40; color: root.t.af } }
                Image { id: face; anchors.centerIn: parent; width: 92; height: 92; sourceSize.width: 184; sourceSize.height: 184; fillMode: Image.PreserveAspectCrop; visible: false; cache: false
                    source: root.userImage ? "file://" + root.userImage.split("/").map(encodeURIComponent).join("/") : root.d.avatar || "" }
                Item { id: rond; anchors.fill: face; visible: false; layer.enabled: true; Rectangle { anchors.fill: parent; radius: width / 2; color: "black" } }
                MultiEffect { anchors.fill: face; visible: face.status === Image.Ready; source: face; maskEnabled: true; maskSource: rond } }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.who; color: root.t.tx; font.family: root.t.fontDisplay; font.pixelSize: 26; font.weight: Font.DemiBold; textFormat: Text.PlainText }
            Rectangle {
                width: parent.width; height: 54; radius: 27; color: root.t.surf; border.width: root.bad || pw.activeFocus ? 2 : 1.5; border.color: root.bad ? "#ef5350" : pw.activeFocus ? root.t.acc : root.t.track
                Behavior on border.color { ColorAnimation { duration: 180 } }
                TextInput {     // le vrai champ : invisible, ce qu'on voit est dessiné à côté
                    id: pw
                    anchors.fill: parent; anchors.rightMargin: 60; opacity: 0; echoMode: TextInput.Password; inputMethodHints: Qt.ImhHiddenText | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText | Qt.ImhSensitiveData; focus: true; activeFocusOnTab: true
                    enabled: !root.opened; selectByMouse: false
                    // on écrit toujours à la fin : c'est là que le curseur dessiné se trouve
                    onCursorPositionChanged: if (cursorPosition !== length) cursorPosition = length
                    HoverHandler { cursorShape: Qt.IBeamCursor }
                    onTextChanged: { if (text && !root.asking) root.ask(); if (text) root.bad = false; rest.restart() }
                    onAccepted: { if (root.asking) root.submit(); else root.ask() }
                    Keys.onEscapePressed: root.sleepUi()
                    Keys.onPressed: (e) => { if (!root.asking) { root.ask(); if (e.text === " " || e.text === "") e.accepted = true } }
                }
                Row { id: dots; x: 22; anchors.verticalCenter: parent.verticalCenter; spacing: 5
                    Repeater { model: Math.min(12, pw.text.length)
                        delegate: Item { id: dot; required property int index; width: root.d.emblems === false ? 12 : 19; height: 20
                            Rectangle { visible: root.d.emblems === false; anchors.centerIn: parent; width: 10; height: 10; radius: 5; color: root.t.tx }
                            Image { visible: root.d.emblems !== false; anchors.centerIn: parent; width: 19; height: 19; sourceSize.width: 38; sourceSize.height: 38; source: "emblemes/" + root.amb + (root.base.light && !root.t.light ? "-sombre" : "") + ".svg" }
                            NumberAnimation on scale { from: 0; to: 1; duration: 300; easing.type: Easing.OutBack } NumberAnimation on rotation { from: -120; to: 0; duration: 300; easing.type: Easing.OutCubic } } } }
                Rectangle {     // le curseur : il clignote quand on peut écrire, et reste plein pendant la frappe
                    id: caret
                    readonly property bool on: pw.activeFocus && root.asking && !root.opened
                    x: 22 + (pw.text.length ? dots.width + 5 : 0); anchors.verticalCenter: parent.verticalCenter
                    width: 2; height: 24; radius: 1; color: root.t.acc; visible: on && lit
                    property bool lit: true
                    Behavior on x { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                    Timer { id: blink; interval: 530; repeat: true; running: caret.on; onTriggered: caret.lit = !caret.lit }
                    Connections { target: pw; function onTextChanged() { caret.lit = true; if (caret.on) blink.restart() } function onActiveFocusChanged() { caret.lit = true } }
                }
                Txt { x: 30; visible: !pw.text.length; anchors.verticalCenter: parent.verticalCenter; font.weight: Font.Medium; color: root.t.mu; text: root.free ? root.tr("Pas de mot de passe", "No password") : root.tr("Mot de passe", "Password") }
                Rectangle { anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter; width: 42; height: 42; radius: 21; color: root.t.acc
                    Trait { anchors.centerIn: parent; name: root.opened ? "unlock" : "arrow"; size: 20; color: root.t.af }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.submit() } }
            }
            Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.WordWrap; maximumLineCount: 3; color: root.bad ? "#ef5350" : root.t.mu
                text: root.msg || (keyb.item && keyb.item.caps ? root.tr("Verr. Maj est activé", "Caps Lock is on") : keyb.item && keyb.item.layout ? root.tr("Clavier : ", "Keyboard: ") + keyb.item.layout : " ")
                Loader { id: keyb; source: "Clavier.qml" }
                MouseArea { anchors.fill: parent; enabled: keyb.item && keyb.item.many; cursorShape: Qt.PointingHandCursor; onClicked: { keyb.item.next(); pw.forceActiveFocus() } } }
        }
    }

    // ------------------------------------------------------------------ veille, changer d'utilisateur, redémarrer, éteindre
    property string armed: ""           // redémarrer et éteindre demandent un deuxième clic
    Loader { id: sess; source: "Session.qml" }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - 84; spacing: 11; opacity: root.asking && !root.opened ? 1 : 0; visible: opacity > 0 && !!sess.item
        Behavior on opacity { NumberAnimation { duration: 300 } }
        Repeater { model: sess.item ? [["moon", "sleep"], ["refresh", "user"], ["restart", "restart"], ["power", "power"]].filter(x => sess.item.can(x[1])) : []
            delegate: Verre { id: pb; required property var modelData; readonly property bool arm: root.armed === modelData[1]; width: arm ? al.width + 74 : 50; height: 50; radius: 25; clip: true; Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                color: arm ? root.t.acc : pm.containsMouse ? root.t.bg : root.glass
                Trait { x: 15; anchors.verticalCenter: parent.verticalCenter; name: pb.modelData[0]; size: 20; color: pb.arm ? root.t.af : root.t.tx }
                Txt { id: al; x: 48; visible: pb.arm; anchors.verticalCenter: parent.verticalCenter; color: root.t.af; text: pb.modelData[1] === "power" ? root.tr("Encore un clic pour éteindre", "Click again to shut down") : root.tr("Encore un clic pour redémarrer", "Click again to restart") }
                MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { const a = pb.modelData[1]; rest.restart(); if ((a === "power" || a === "restart") && root.armed !== a) { root.armed = a; disarm.restart(); return } root.armed = ""; sess.item.act(a) } } } }
        Timer { id: disarm; interval: 4000; onTriggered: root.armed = "" }
    }

    // ------------------------------------------------------------------ entrée et sortie
    Rectangle { id: black; anchors.fill: parent; color: "black"; opacity: 0 }
    NumberAnimation { id: appear; target: black; property: "opacity"; from: 1; to: 0; duration: 450; easing.type: Easing.OutQuad }
    // en sortant, il ne reste que le fond d'écran, le même que sur le bureau
    NumberAnimation { id: leave; targets: [clock, info]; property: "opacity"; to: 0; duration: 380; easing.type: Easing.InQuad }
}
