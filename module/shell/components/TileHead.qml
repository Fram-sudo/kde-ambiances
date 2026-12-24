// Titre de tuile : icône d'accent + texte.
import QtQuick
Row {
    id: h
    property var cc
    property string icon: "circle"
    property string text: ""
    spacing: 8
    height: 20
    Icon { name: h.icon; size: 17; color: h.cc.t.at; anchors.verticalCenter: parent.verticalCenter }
    Label { cc: h.cc; text: h.text; px: 14.5; bold: true; anchors.verticalCenter: parent.verticalCenter }
}
