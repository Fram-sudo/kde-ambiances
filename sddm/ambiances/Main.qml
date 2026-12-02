// Écran de connexion SDDM des Ambiances : le même que l'écran de verrouillage (cadenas, anneaux,
// « Bonjour »), branché sur SDDM au lieu de kscreenlocker. L'ambiance est celle par défaut
// (current.js, écrit par « ambiance default »).
import QtQuick
import "Ambiances.js" as Amb
import "current.js" as Current

Item {
    id: main
    width: 1920; height: 1080
    readonly property var t: Amb.byId(Current.id)

    // utilisateurs connus : on prend le dernier connecté
    property var users: []
    Repeater {
        model: userModel
        delegate: Item { required property string name; required property string realName; required property string icon
            Component.onCompleted: main.users = main.users.concat([{ name: name, realName: realName, icon: icon }]) }
    }
    readonly property var user: users.find(u => u.name === userModel.lastUser) || users[0] || { name: userModel.lastUser || "", realName: "", icon: "" }

    // l'écran de verrouillage attend un « authenticator » : on lui en fabrique un qui parle à SDDM
    QtObject {
        id: adapter
        signal failed(int kind)
        signal succeeded()
        property string infoMessage: ""
        property string errorMessage: ""
        function startAuthenticating() {}
        function respond(pw) { sddm.login(main.user.name, pw, sessionModel.lastIndex) }
    }
    Connections {
        target: sddm
        function onLoginFailed() { adapter.failed(0) }
        function onLoginSucceeded() { adapter.succeeded() }
    }

    LockScreen {
        anchors.fill: parent
        auth: adapter
        quitOnUnlock: false
        ambianceId: Current.id
        userName: main.user.realName || main.user.name
        userImage: main.user.icon ? "file://" + main.user.icon : ""
    }

    // éteindre / redémarrer, en bas à droite
    Row {
        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 28
        spacing: 10
        Repeater {
            readonly property bool fr: (Qt.locale().name || "fr").indexOf("fr") === 0
            model: [[fr ? "Redémarrer" : "Restart", () => sddm.reboot(), sddm.canReboot], [fr ? "Éteindre" : "Shut down", () => sddm.powerOff(), sddm.canPowerOff]]
            delegate: Rectangle {
                required property var modelData
                visible: modelData[2]
                width: lbl.implicitWidth + 28; height: 36; radius: 18
                color: ma.containsMouse ? main.t.acc : Qt.tint(main.t.bg, main.t.surf)
                border.width: 1; border.color: main.t.bd
                Text { id: lbl; anchors.centerIn: parent; text: modelData[0]; font.family: main.t.fontBody; font.pixelSize: 13; font.bold: true
                    color: ma.containsMouse ? main.t.af : main.t.tx }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: modelData[1]() }
            }
        }
    }
}
