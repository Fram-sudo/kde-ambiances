import QtQuick

Rectangle {
    id: root
    color: "#faf4e8"
    property int stage

    Column {
        anchors.centerIn: parent
        spacing: 26
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Kiku"
            color: "#3a2418"
            font.family: "Zen Old Mincho"
            font.pixelSize: 44
            font.weight: Font.DemiBold
            opacity: root.stage > 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 500 } }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 220; height: 4; radius: 2
            color: Qt.rgba(0.659, 0.282, 0.047, 0.18)
            Rectangle {
                height: parent.height; radius: 2
                color: "#a8480c"
                width: parent.width * Math.min(root.stage, 6) / 6
                Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            }
        }
    }
}
