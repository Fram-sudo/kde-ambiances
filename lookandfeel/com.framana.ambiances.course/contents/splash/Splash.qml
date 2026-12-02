import QtQuick

Rectangle {
    id: root
    color: "#0e0f12"
    property int stage

    Column {
        anchors.centerIn: parent
        spacing: 26
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Course de rue"
            color: "#f1ede6"
            font.family: "Space Grotesk"
            font.pixelSize: 44
            font.weight: Font.DemiBold
            opacity: root.stage > 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 500 } }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 220; height: 4; radius: 2
            color: Qt.rgba(1.000, 0.624, 0.110, 0.18)
            Rectangle {
                height: parent.height; radius: 2
                color: "#ff9f1c"
                width: parent.width * Math.min(root.stage, 6) / 6
                Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            }
        }
    }
}
