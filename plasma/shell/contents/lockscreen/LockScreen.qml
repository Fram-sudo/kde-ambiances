// Écran de verrouillage des Ambiances (kscreenlocker, Plasma 6).
// Le déverrouillage passe toujours par PAM (mot de passe, empreinte ou YubiKey selon ta config).
// Pour tester sans risque : /usr/lib/kscreenlocker_greet --testing
import QtQuick
import QtQuick.Shapes
import "Ambiances.js" as Amb
import "current.js" as Current

Item {
    id: root
    // Propriétés et signaux attendus par kscreenlocker (comme le thème Breeze)
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    implicitWidth: 1440
    implicitHeight: 900

    // tout ce qui vient de l'extérieur peut être remplacé (l'écran de connexion SDDM réutilise ce fichier)
    property string ambianceId: Current.id
    property var auth: (typeof authenticator !== "undefined") ? authenticator : null
    property bool quitOnUnlock: true
    function finish() { if (quitOnUnlock) Qt.quit() }
    readonly property var t: Amb.byId(ambianceId)
    readonly property real k: Math.max(0.6, Math.min(width / 1440, height / 900))
    property bool fr: (Qt.locale().name || "fr").indexOf("fr") === 0
    function tr(f, e) { return fr ? f : e }
    property string userName: (typeof kscreenlocker_userName !== "undefined" && kscreenlocker_userName) ? kscreenlocker_userName : "Utilisateur"
    readonly property string firstName: userName.split(" ")[0]
    property url userImage: (typeof kscreenlocker_userImage !== "undefined") ? kscreenlocker_userImage : ""
    readonly property bool hasAuth: !!auth

    // phase : idle, error, ok1 (repli), ok2 (cadenas), ok3 (Bonjour), ok4 (sortie)
    property string phase: "idle"
    property int fails: 0
    property real coolUntil: 0
    property real now: Date.now()
    property real lastAct: Date.now()
    property bool showPwd: false
    property string pending: ""
    readonly property int coolLeft: Math.max(0, Math.ceil((coolUntil - now) / 1000))
    readonly property bool ok: phase.indexOf("ok") === 0
    readonly property color ringCol: (phase === "error" || coolLeft > 0) ? "#ef4444" : t.acc
    readonly property bool idle: phase === "idle" && pwd.text.length === 0 && now - lastAct > 8000

    Timer { interval: 250; running: true; repeat: true; onTriggered: root.now = Date.now() }

    Component.onCompleted: { if (hasAuth) root.auth.startAuthenticating(); pwd.forceActiveFocus() }

    function submit() {
        if (ok || coolLeft > 0) return
        if (!hasAuth) { fail(); return }
        if (typeof root.auth.respond === "function") root.auth.respond(pwd.text)
        else if (typeof root.auth.tryUnlock === "function") root.auth.tryUnlock(pwd.text)
    }
    function fail() {
        fails += 1
        if (fails >= 3) { coolUntil = Date.now() + 30000; fails = 0 }
        phase = "error"; pwd.text = ""
        errorTimer.restart()
    }
    Timer { id: errorTimer; interval: 1400; onTriggered: { if (root.phase === "error") root.phase = "idle"; if (root.hasAuth) root.auth.startAuthenticating() } }

    Connections {
        target: root.hasAuth ? root.auth : null
        ignoreUnknownSignals: true
        function onFailed(kind) { if (kind === undefined || kind === 0) root.fail() }
        function onSucceeded() { root.startUnlock() }
    }
    onClearPassword: pwd.text = ""

    onPhaseChanged: if (phase === "ok2") { flashAnim.start(); shackleAnim.start() }
    function startUnlock() {
        phase = "ok1"
        seq.start()
    }
    SequentialAnimation {
        id: seq
        PauseAnimation { duration: 550 }
        ScriptAction { script: root.phase = "ok2" }
        PauseAnimation { duration: 800 }
        ScriptAction { script: root.phase = "ok3" }
        PauseAnimation { duration: 1550 }
        ScriptAction { script: root.phase = "ok4" }
        PauseAnimation { duration: 650 }
        ScriptAction { script: root.finish() }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: root.lastAct = Date.now()
        onClicked: { if (root.ok && root.phase !== "ok4") { seq.stop(); root.phase = "ok4"; quitTimer.start() } else pwd.forceActiveFocus() }
    }
    Timer { id: quitTimer; interval: 600; onTriggered: root.finish() }

    // ------------------------------------------------------------ fond
    Item {
        id: scene
        anchors.fill: parent
        opacity: root.phase === "ok4" ? 0 : 1
        scale: root.phase === "ok4" ? 1.04 : 1
        Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InQuad } }
        Behavior on scale { NumberAnimation { duration: 600 } }

        Backdrop { anchors.fill: parent; ambianceId: root.ambianceId }
        Rectangle { anchors.fill: parent; color: root.t.tint }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient { GradientStop { position: 0; color: "#00000000" } GradientStop { position: 1; color: "#40000000" } }
        }
        Rectangle {   // voile "flou profond" pendant le Bonjour
            anchors.fill: parent
            color: root.t.bg
            opacity: (root.phase === "ok3" || root.phase === "ok4") ? 0.55 : 0
            Behavior on opacity { NumberAnimation { duration: 1100 } }
        }

        // ------------------------------------------------------------ heure
        Column {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            y: rings.y - height - 28 * root.k
            spacing: 2
            opacity: root.ok ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 300 } }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                textFormat: Text.StyledText
                text: Qt.formatTime(new Date(root.now), "HH") + "<font color='" + root.ringCol + "'>:</font>" + Qt.formatTime(new Date(root.now), "mm")
                font.family: root.t.fontDisplay; font.pixelSize: 66 * root.k; font.weight: Font.Bold; color: root.t.tx
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: { const s = new Date(root.now).toLocaleDateString(Qt.locale(), "dddd d MMMM yyyy"); return s.charAt(0).toUpperCase() + s.slice(1) }
                font.family: root.t.fontBody; font.pixelSize: 15 * root.k; color: root.t.mu
            }
        }

        // ------------------------------------------------------------ anneaux + avatar + cadenas
        Item {
            id: rings
            width: 260 * root.k; height: width
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.5 - height * 0.62
            scale: root.idle ? 0.92 : 1
            Behavior on scale { NumberAnimation { duration: 1000 } }
            property real shakeX: 0
            transform: Translate { x: rings.shakeX }
            SequentialAnimation {
                running: root.phase === "error"
                NumberAnimation { target: rings; property: "shakeX"; to: -12; duration: 60 }
                NumberAnimation { target: rings; property: "shakeX"; to: 12; duration: 80 }
                NumberAnimation { target: rings; property: "shakeX"; to: -8; duration: 80 }
                NumberAnimation { target: rings; property: "shakeX"; to: 6; duration: 80 }
                NumberAnimation { target: rings; property: "shakeX"; to: 0; duration: 60 }
            }
            SequentialAnimation {
                running: root.phase === "ok1"
                NumberAnimation { target: rings; property: "scale"; to: 1.06; duration: 220 }
                NumberAnimation { target: rings; property: "scale"; to: 0.96; duration: 330 }
            }

            Item {
                id: decor
                anchors.fill: parent
                opacity: (root.phase === "ok2" || root.phase === "ok3" || root.phase === "ok4") ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 500 } }
                // radar
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: 3 * root.k; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        strokeColor: root.ringCol
                        PathAngleArc { centerX: rings.width / 2; centerY: rings.height / 2; radiusX: rings.width / 2 - 2; radiusY: radiusX; startAngle: 0; sweepAngle: 80 }
                    }
                    RotationAnimation on rotation { running: !root.ok; loops: Animation.Infinite; from: 0; to: 360; duration: 4000 }
                }
                Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border.width: 1; border.color: root.t.bd }
                Rectangle {
                    anchors.fill: parent; anchors.margins: 16 * root.k; radius: width / 2; color: "transparent"
                    border.width: 2; border.color: root.ringCol; opacity: 0.5
                    // pointillés : on simule avec un Shape en tirets
                    visible: false
                }
                Shape {
                    anchors.fill: parent; anchors.margins: 16 * root.k
                    preferredRendererType: Shape.CurveRenderer
                    opacity: 0.5
                    ShapePath {
                        strokeColor: root.ringCol; strokeWidth: 2; fillColor: "transparent"; strokeStyle: ShapePath.DashLine; dashPattern: [3, 4]
                        PathAngleArc { centerX: (rings.width - 32 * root.k) / 2; centerY: centerX; radiusX: centerX - 1; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
                    }
                    RotationAnimation on rotation { running: !root.ok; loops: Animation.Infinite; from: 0; to: 360; duration: 30000 }
                }
                Shape {
                    anchors.fill: parent; anchors.margins: 34 * root.k
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: root.ringCol; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: (rings.width - 68 * root.k) / 2; centerY: centerX; radiusX: centerX - 1; radiusY: radiusX; startAngle: -40; sweepAngle: 80 }
                    }
                    ShapePath {
                        strokeColor: root.ringCol; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: (rings.width - 68 * root.k) / 2; centerY: centerX; radiusX: centerX - 1; radiusY: radiusX; startAngle: 140; sweepAngle: 80 }
                    }
                    RotationAnimation on rotation { running: !root.ok; loops: Animation.Infinite; from: 360; to: 0; duration: 12000 }
                }
                // onde à chaque frappe
                Rectangle {
                    id: ripple
                    anchors.centerIn: parent
                    width: 160 * root.k; height: width; radius: width / 2
                    color: "transparent"; border.width: 2; border.color: root.ringCol; opacity: 0
                    ParallelAnimation {
                        id: rippleAnim
                        NumberAnimation { target: ripple; property: "scale"; from: 0.85; to: 1.35; duration: 600; easing.type: Easing.OutCubic }
                        NumberAnimation { target: ripple; property: "opacity"; from: 0.8; to: 0; duration: 600 }
                    }
                }
                // respiration
                Rectangle {
                    anchors.centerIn: parent
                    width: 150 * root.k; height: width; radius: width / 2
                    color: root.ringCol
                    SequentialAnimation on opacity { running: !root.ok; loops: Animation.Infinite
                        NumberAnimation { to: 0.28; duration: 2200; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 0.12; duration: 2200; easing.type: Easing.InOutSine } }
                }
                // avatar
                Rectangle {
                    id: avatar
                    anchors.centerIn: parent
                    width: 128 * root.k; height: width; radius: width / 2
                    color: root.t.acc
                    clip: true
                    Text {
                        anchors.centerIn: parent
                        visible: avatarImg.status !== Image.Ready
                        text: root.firstName.charAt(0).toUpperCase()
                        font.family: root.t.fontDisplay; font.pixelSize: 52 * root.k; font.weight: Font.Bold; color: root.t.af
                    }
                    Image {
                        id: avatarImg
                        anchors.fill: parent
                        source: root.userImage
                        fillMode: Image.PreserveAspectCrop
                        visible: status === Image.Ready
                        layer.enabled: true
                    }
                    opacity: root.ok ? 0 : 1
                    scale: root.ok ? 0.6 : 1
                    Behavior on opacity { NumberAnimation { duration: 300 } }
                    Behavior on scale { NumberAnimation { duration: 400 } }
                }
                // compte à rebours
                Rectangle {
                    anchors.centerIn: parent
                    width: 128 * root.k; height: width; radius: width / 2
                    color: "#a6000000"
                    visible: root.coolLeft > 0
                    Text { anchors.centerIn: parent; text: root.coolLeft + " s"; color: "#ef4444"; font.pixelSize: 40 * root.k; font.weight: Font.Bold; font.family: root.t.fontDisplay }
                }
            }

            // Le cadenas : petit dans son badge, il monte au centre, grandit, s'ouvre, puis remonte.
            Item {
                id: badge
                width: 40 * root.k; height: width
                x: rings.width / 2 - width / 2
                y: rings.height - 30 * root.k - height
                transform: Translate {
                    y: root.phase === "ok1" || root.phase === "ok2" ? -80 * root.k : (root.phase === "ok3" || root.phase === "ok4") ? -230 * root.k : 0
                    Behavior on y { NumberAnimation { duration: 600; easing.type: Easing.InOutCubic } }
                }
                Rectangle {
                    anchors.fill: parent; radius: width / 2
                    color: root.t.surf; border.width: 1; border.color: root.ringCol
                    opacity: root.ok ? 0 : 1; scale: root.ok ? 2.2 : 1
                    Behavior on opacity { NumberAnimation { duration: 350 } }
                    Behavior on scale { NumberAnimation { duration: 350 } }
                }
                Rectangle {   // flash
                    id: flash
                    anchors.centerIn: parent
                    width: 360 * root.k; height: width; radius: width / 2
                    color: root.t.acc; opacity: 0
                    SequentialAnimation {
                        id: flashAnim
                        PauseAnimation { duration: 450 }
                        ParallelAnimation {
                            NumberAnimation { target: flash; property: "opacity"; from: 0.0; to: 0.45; duration: 250 }
                            NumberAnimation { target: flash; property: "scale"; from: 0.4; to: 1.2; duration: 250 }
                        }
                        NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 600 }
                    }
                }
                Shape {
                    id: padlock
                    width: 140 * root.k; height: 160 * root.k
                    anchors.centerIn: parent
                    preferredRendererType: Shape.CurveRenderer
                    scale: root.phase === "ok1" || root.phase === "ok2" ? 1 : (root.phase === "ok3" || root.phase === "ok4") ? 0.62 : 0.13
                    Behavior on scale { NumberAnimation { duration: 600; easing.type: Easing.OutBack } }
                    readonly property real u: width / 60
                    // anse : se soulève puis pivote autour de sa branche droite
                    Shape {
                        id: shackle
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        property real lift: 0
                        property real turn: 0
                        transform: [
                            Rotation { origin.x: 45 * padlock.u; origin.y: 32 * padlock.u; angle: shackle.turn },
                            Translate { y: -shackle.lift * padlock.u }
                        ]
                        ShapePath {
                            strokeColor: root.ringCol; strokeWidth: 6 * padlock.u; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                            startX: 15 * padlock.u; startY: 32 * padlock.u
                            PathLine { x: 15 * padlock.u; y: 20 * padlock.u }
                            PathArc { x: 45 * padlock.u; y: 20 * padlock.u; radiusX: 15 * padlock.u; radiusY: 15 * padlock.u }
                            PathLine { x: 45 * padlock.u; y: 32 * padlock.u }
                        }
                        SequentialAnimation {
                            id: shackleAnim
                            PauseAnimation { duration: 200 }
                            NumberAnimation { target: shackle; property: "lift"; to: 9; duration: 300; easing.type: Easing.OutCubic }
                            NumberAnimation { target: shackle; property: "turn"; to: 38; duration: 450; easing.type: Easing.OutBack }
                        }
                    }
                    ShapePath {
                        strokeWidth: -1; fillColor: root.ringCol
                        PathRectangle { x: 6 * padlock.u; y: 30 * padlock.u; width: 48 * padlock.u; height: 36 * padlock.u; radius: 9 * padlock.u }
                    }
                    ShapePath {
                        strokeWidth: -1; fillColor: root.t.af
                        PathAngleArc { centerX: 30 * padlock.u; centerY: 45 * padlock.u; radiusX: 4.5 * padlock.u; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
                    }
                    ShapePath {
                        strokeWidth: -1; fillColor: root.t.af
                        PathRectangle { x: 28 * padlock.u; y: 46 * padlock.u; width: 4 * padlock.u; height: 10 * padlock.u; radius: 2 * padlock.u }
                    }
                }
            }
        }

        // ------------------------------------------------------------ nom, champ, messages
        Column {
            id: form
            anchors.horizontalCenter: parent.horizontalCenter
            y: rings.y + rings.height + 4 * root.k
            spacing: 14 * root.k
            opacity: root.ok ? 0 : (root.idle ? 0 : 1)
            Behavior on opacity { NumberAnimation { duration: root.ok ? 300 : 800 } }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.userName
                font.family: root.t.fontDisplay; font.pixelSize: 22 * root.k; font.weight: Font.Bold; color: root.t.tx
            }
            Rectangle {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                width: 340 * root.k; height: 54 * root.k; radius: height / 2
                color: root.t.surf; border.width: 1; border.color: root.ringCol
                transform: Translate { x: rings.shakeX }
                Row {
                    anchors.left: parent.left; anchors.leftMargin: 20 * root.k
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8 * root.k
                    Text {
                        visible: pwd.text.length === 0
                        text: root.tr("Mot de passe", "Password")
                        font.family: root.t.fontBody; font.pixelSize: 15 * root.k; color: root.t.mu
                    }
                    Repeater {
                        model: root.showPwd ? 0 : Math.min(pwd.text.length, 18)
                        delegate: Rectangle {
                            width: 10 * root.k; height: width; radius: width / 2; color: root.t.acc
                            NumberAnimation on scale { from: 0; to: 1; duration: 180; easing.type: Easing.OutBack }
                        }
                    }
                    Text {
                        visible: root.showPwd && pwd.text.length > 0
                        text: pwd.text
                        font.family: root.t.fontBody; font.pixelSize: 16 * root.k; font.weight: Font.Bold; color: root.t.tx
                    }
                }
                TextInput {
                    id: pwd
                    anchors.fill: parent
                    opacity: 0
                    echoMode: TextInput.Password
                    focus: true
                    enabled: root.coolLeft === 0 && !root.ok
                    onTextEdited: { root.lastAct = Date.now(); if (root.phase === "error") root.phase = "idle"; rippleAnim.restart() }
                    onAccepted: root.submit()
                    Keys.onEscapePressed: text = ""
                }
                Rectangle {   // œil
                    anchors.right: go.left; anchors.rightMargin: 4 * root.k; anchors.verticalCenter: parent.verticalCenter
                    width: 34 * root.k; height: width; radius: width / 2; color: "transparent"
                    Text { anchors.centerIn: parent; text: root.showPwd ? "◉" : "◎"; color: root.t.mu; font.pixelSize: 16 * root.k }
                    MouseArea { anchors.fill: parent; onClicked: { root.showPwd = !root.showPwd; pwd.forceActiveFocus() } }
                }
                Rectangle {
                    id: go
                    anchors.right: parent.right; anchors.rightMargin: 7 * root.k; anchors.verticalCenter: parent.verticalCenter
                    width: 40 * root.k; height: width; radius: width / 2; color: root.ringCol
                    Text { anchors.centerIn: parent; text: "→"; color: root.t.af; font.pixelSize: 20 * root.k; font.weight: Font.Bold }
                    MouseArea { anchors.fill: parent; onClicked: root.submit() }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.coolLeft > 0 ? root.tr("Trop d’essais : réessaie dans " + root.coolLeft + " s", "Too many attempts: try again in " + root.coolLeft + " s")
                    : root.phase === "error" ? root.tr("Mot de passe incorrect", "Wrong password")
                    : (root.hasAuth && root.auth.infoMessage) ? root.auth.infoMessage
                    : (root.hasAuth && root.auth.errorMessage) ? root.auth.errorMessage : ""
                font.family: root.t.fontBody; font.pixelSize: 13 * root.k; font.weight: Font.Bold
                color: (root.phase === "error" || root.coolLeft > 0) ? "#ef4444" : root.t.mu
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12 * root.k
                Text {
                    visible: capsProbe.item ? capsProbe.item.caps : false
                    text: root.tr("⇪ Verr. Maj. activé", "⇪ Caps Lock is on")
                    color: "#f59e0b"; font.pixelSize: 12 * root.k; font.weight: Font.Bold; font.family: root.t.fontBody
                }
                Text {
                    visible: root.fails > 0
                    text: root.tr("Essai " + root.fails + " sur 3", "Attempt " + root.fails + " of 3")
                    color: root.t.mu; font.pixelSize: 12 * root.k; font.family: root.t.fontBody
                }
            }
            Rectangle {   // langue
                anchors.horizontalCenter: parent.horizontalCenter
                width: langTxt.width + 26 * root.k; height: 34 * root.k; radius: height / 2
                color: root.t.surf
                Text { id: langTxt; anchors.centerIn: parent; text: root.fr ? "FR" : "EN"; color: root.t.tx; font.pixelSize: 12 * root.k; font.weight: Font.Bold; font.family: root.t.fontBody }
                MouseArea { anchors.fill: parent; onClicked: { root.fr = !root.fr; pwd.forceActiveFocus() } }
            }
        }

        Loader { id: capsProbe; source: "CapsProbe.qml" }

        // ------------------------------------------------------------ Bonjour
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.5 + 10 * root.k
            spacing: 12 * root.k
            visible: root.phase === "ok3" || root.phase === "ok4"
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater {
                    model: (root.tr("Bonjour, ", "Hello, ") + root.firstName).split("")
                    delegate: Text {
                        id: letter
                        required property int index
                        required property string modelData
                        text: modelData === " " ? " " : modelData
                        font.family: root.t.fontDisplay; font.pixelSize: 64 * root.k; font.weight: Font.Bold; color: root.t.tx
                        opacity: 0
                        transform: Translate { id: tl; y: 18 }
                        SequentialAnimation {
                            running: root.phase === "ok3"
                            PauseAnimation { duration: letter.index * 45 }
                            ParallelAnimation {
                                NumberAnimation { target: letter; property: "opacity"; to: 1; duration: 450 }
                                NumberAnimation { target: tl; property: "y"; to: 0; duration: 450; easing.type: Easing.OutBack }
                            }
                        }
                    }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(new Date(root.now), "HH:mm") + " · " + new Date(root.now).toLocaleDateString(Qt.locale(), "dddd d MMMM")
                font.family: root.t.fontBody; font.pixelSize: 15 * root.k; color: root.t.mu
                opacity: 0
                NumberAnimation on opacity { running: root.phase === "ok3"; to: 1; duration: 600 }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 24
            visible: root.ok
            text: root.tr("Clique pour passer", "Click to skip")
            color: root.t.mu; opacity: 0.7; font.pixelSize: 12; font.family: root.t.fontBody
        }
    }
}
