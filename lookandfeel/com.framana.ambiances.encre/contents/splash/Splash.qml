import QtQuick

// Écran de chargement de KDE (généré par tools/gen_lnf.py). Même mise en page que l'accueil de la coque :
// quand KDE le ferme, la coque affiche le même texte au même endroit, puis fond vers le bureau.
Rectangle {
    id: root
    color: "#f3eee3"
    property int stage
    readonly property string name: "__PRENOM__"
    readonly property int hour: new Date().getHours()
    readonly property string hello: (hour >= 18 || hour < 5 ? "Bonsoir" : "Bonjour") + (name && name.indexOf("__") < 0 ? " " + name : "")
    Column {
        anchors.centerIn: parent
        spacing: 18
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            Repeater {
                model: root.hello.length
                delegate: Text {
                    id: ch
                    required property int index
                    text: root.hello.charAt(index)
                    color: "#1d1b18"
                    font.family: "Shippori Mincho"; font.pixelSize: 64; font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                    opacity: 0
                    transform: Translate { id: rise; y: 14 }
                    SequentialAnimation {
                        running: true
                        PauseAnimation { duration: 250 + ch.index * 70 }
                        ParallelAnimation {
                            NumberAnimation { target: ch; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutQuad }
                            NumberAnimation { target: rise; property: "y"; to: 0; duration: 520; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 10; height: 10; radius: 5; color: "#b3261e"
            opacity: 0
            NumberAnimation on opacity { running: true; to: 1; duration: 500; easing.type: Easing.OutQuad }
        }
    }
}
