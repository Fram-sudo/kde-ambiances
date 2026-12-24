import QtQuick

// Écran de chargement de KDE (généré par tools/gen_lnf.py). Même dessin que l'accueil de la coque : quand
// KDE le ferme, la coque affiche la même image, puis le bureau s'ouvre.
Rectangle {
    id: root
    color: "#2a2238"
    property int stage
    readonly property string name: "__PRENOM__"
    readonly property int hour: new Date().getHours()
    readonly property bool fr: Qt.locale().name.indexOf("fr") === 0
    readonly property string hello: (hour >= 18 || hour < 5 ? (fr ? "Bonsoir" : "Good evening") : (fr ? "Bonjour" : "Hello")) + (name && name.indexOf("__") < 0 ? " " + name : "")
    Image { anchors.fill: parent; anchors.margins: -20; fillMode: Image.PreserveAspectCrop; smooth: true; opacity: 0.22; source: "fond.jpg" }
    Image {
        id: em
        width: 130; height: 130; sourceSize.width: 260; sourceSize.height: 260; smooth: true; mipmap: true
        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 - 138
        source: "data:image/svg+xml;utf8,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20viewBox%3D%220%200%2024%2024%22%20fill%3D%22none%22%20stroke%3D%22%23ffbdad%22%20stroke-linecap%3D%22round%22%20stroke-linejoin%3D%22round%22%3E%3Ccircle%20cx%3D%2212%22%20cy%3D%2212%22%20r%3D%229.6%22%20fill%3D%22%23ffbdad%22%20stroke%3D%22none%22%2F%3E%3Ccircle%20cx%3D%2212%22%20cy%3D%2212%22%20r%3D%223.6%22%20fill%3D%22%232a2238%22%20stroke%3D%22none%22%2F%3E%3Ccircle%20cx%3D%2212%22%20cy%3D%2212%22%20r%3D%221.2%22%20fill%3D%22%23ffbdad%22%20stroke%3D%22none%22%2F%3E%3Cpath%20d%3D%22M5.6%2012A6.4%206.4%200%200%201%2012%205.6%22%20stroke%3D%22%232a2238%22%20stroke-width%3D%221.1%22%2F%3E%3C%2Fsvg%3E"
        ParallelAnimation { running: true
            NumberAnimation { target: em; property: "scale"; from: 0.3; to: 1; duration: 1500; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            NumberAnimation { target: em; property: "rotation"; from: -140; to: 0; duration: 1500; easing.type: Easing.OutCubic }
            NumberAnimation { target: em; property: "opacity"; from: 0; to: 1; duration: 500 } }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 + 18
        Repeater {
            model: root.hello.length
            delegate: Text {
                id: ch
                required property int index
                text: root.hello.charAt(index); color: "#f4ecf2"; font.family: "Quicksand"; font.pixelSize: 64; font.weight: Font.DemiBold; renderType: Text.NativeRendering
                opacity: 0
                transform: Translate { id: rise; y: 16 }
                SequentialAnimation { running: true
                    PauseAnimation { duration: 250 + ch.index * 55 }
                    ParallelAnimation {
                        NumberAnimation { target: ch; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutQuad }
                        NumberAnimation { target: rise; property: "y"; to: 0; duration: 550; easing.type: Easing.OutCubic } } }
            }
        }
    }
    // la barre suit les étapes du chargement de KDE (1 à 6)
    Rectangle { width: 260; height: 5; radius: 2.5; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 + 124; color: "#2bf4ecf2"
        Rectangle { height: 5; radius: 2.5; color: "#ffb4a2"; width: parent.width * Math.max(0.06, Math.min(1, root.stage / 6)); Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } } } }
}
