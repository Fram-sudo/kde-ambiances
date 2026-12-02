import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    Row { anchors.verticalCenter: parent.verticalCenter; spacing: 10
        Icon { name: "globe"; size: 19; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Label { cc: r.cc; bold: true; px: 14; text: "Firefox"; anchors.verticalCenter: parent.verticalCenter } }
    Row { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
        IconButton { cc: r.cc; size: 36; icon: "window"; tip: r.cc.tr("Nouvelle fenêtre (Ctrl + N)", "New window (Ctrl + N)"); onClicked: { r.cc.requestClose(); r.cc.sh("firefox --new-window") } }
        IconButton { cc: r.cc; size: 36; icon: "shield"; tip: r.cc.tr("Navigation privée (Ctrl + Maj + P)", "Private window (Ctrl + Shift + P)"); onClicked: { r.cc.requestClose(); r.cc.sh("firefox --private-window") } } }
}
