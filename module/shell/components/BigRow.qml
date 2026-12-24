// Rangée d'une tuile : icône ronde (ou celle d'une appli), un titre, un état, des boutons à droite.
import QtQuick
import Quickshell
import ".."

Item {
    id: b
    property var cc
    property string icon: ""
    property string app: ""              // nom d'icône d'une appli
    property string title: ""
    property string sub: ""
    default property alias content: right.data
    Rectangle { id: d; visible: !b.app; width: Math.min(46, parent.height); height: width; radius: width / 2; color: b.cc.t.soft; anchors.verticalCenter: parent.verticalCenter
        Icon { anchors.centerIn: parent; name: b.icon || "circle"; size: 22; color: b.cc.t.at } }
    Image { visible: !!b.app; width: 44; height: 44; anchors.verticalCenter: parent.verticalCenter; sourceSize.width: 88; sourceSize.height: 88; cache: false; source: b.app ? Quickshell.iconPath(b.app, "application-x-executable") : "" }
    Column { x: d.width + 13; width: Math.max(0, right.x - x - 8); anchors.verticalCenter: parent.verticalCenter; spacing: 1
        Label { cc: b.cc; px: 15.5; bold: true; width: parent.width; text: b.title }
        Label { visible: b.sub !== ""; cc: b.cc; px: 12.5; muted: true; width: parent.width; text: b.sub } }
    Row { id: right; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6 }
}
