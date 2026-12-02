import QtQuick

Rectangle {
    id: c
    property var cc
    property string text: ""
    property string icon: ""
    property bool active: false
    property real h: 28
    property string tip: ""
    signal clicked()
    implicitHeight: h
    implicitWidth: row.implicitWidth + h * 0.8
    radius: h / 2
    color: active ? cc.t.acc : cc.t.surf
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Icon { visible: c.icon !== ""; name: c.icon || "circle"; size: c.h * 0.48; color: c.active ? c.cc.t.af : c.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
        Text { text: c.text; font.family: c.cc.t.fontBody; font.pixelSize: Math.round(c.h * 0.43); font.weight: Font.Bold; color: c.active ? c.cc.t.af : c.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea {
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onClicked: c.clicked()
        onEntered: if (c.tip) c.cc.showTip(c, c.tip)
        onExited: c.cc.hideTip(c)
    }
}
