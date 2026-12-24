// Icône d'une appli, par son nom. À part : sans Kirigami, elle manque, et c'est tout.
import QtQuick
Loader {
    id: l
    property string name: ""
    property real size: 32
    width: size; height: size
    source: name ? "IconeKde.qml" : ""
    onLoaded: item.source = Qt.binding(() => l.name)
}
