// Titre de tuile : icône d'accent + texte.
import QtQuick
Row {
    id: h
    property var cc
    property string icon: "circle"
    property string text: ""
    spacing: 7
    height: 18
    Icon { name: h.icon; size: 15; color: h.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
    Label { cc: h.cc; text: h.text; px: 13; bold: true; anchors.verticalCenter: parent.verticalCenter }
}
