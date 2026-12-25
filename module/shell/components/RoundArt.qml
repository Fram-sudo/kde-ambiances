// Image découpée proprement (pochette, avatar) : ronde ou à coins arrondis, recadrée sans
// déformer. ClippingRectangle de Quickshell : découpe faite par la carte graphique.
import QtQuick
import Quickshell.Widgets

ClippingRectangle {
    id: ra
    property string source: ""
    property string tip: ""             // bulle du centre de contrôle
    property string tipSub: ""
    readonly property bool ready: img.status === Image.Ready
    color: "transparent"
    radius: width / 2
    Image {
        id: img
        anchors.fill: parent
        source: ra.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: !String(ra.source).startsWith("image://")   // jamais pour les icônes KDE (KIconLoader plante hors du fil principal)
        smooth: true
        mipmap: true
        sourceSize: Qt.size(ra.width * 2, ra.height * 2)
        cache: true
    }
}
