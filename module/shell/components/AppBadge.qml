// Icône d'une notification : l'icône de l'appli qui l'envoie (Discord, Firefox…), avec la photo
// envoyée par l'appli (avatar, pochette) en petite pastille ronde dans le coin, comme sur Android.
// Sans icône d'appli connue : la photo seule, sinon une cloche.
import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: b
    property string icon: ""            // nom d'icône KDE ou chemin d'image
    property string image: ""           // photo jointe à la notification
    property real size: 38
    property color bg: "transparent"    // fond de la cloche de secours
    property color fallback: "white"    // couleur de la cloche
    property color ring: "black"        // liseré autour de la petite photo (couleur du fond de la carte)
    width: size; height: size
    readonly property string iconSrc: !icon ? "" : /^(\/|file:)/.test(icon) ? (icon.charAt(0) === "/" ? "file://" + icon : icon) : Quickshell.iconPath(icon, true)
    RoundArt { anchors.fill: parent; visible: !b.iconSrc && !!b.image; source: !b.iconSrc ? b.image : "" }
    Rectangle {
        anchors.fill: parent; radius: width / 2; color: b.bg; visible: !b.iconSrc && !b.image
        Icon { anchors.centerIn: parent; name: "bell"; size: b.size * 0.47; color: b.fallback }
    }
    IconImage { anchors.centerIn: parent; implicitSize: b.size * 0.86; visible: !!b.iconSrc; source: b.iconSrc }
    Rectangle {
        visible: !!b.iconSrc && !!b.image
        width: Math.round(b.size * 0.5); height: width; radius: width / 2; color: b.ring
        x: b.size - width * 0.8; y: b.size - height * 0.8
        RoundArt { anchors.fill: parent; anchors.margins: 1.5; source: parent.visible ? b.image : "" }
    }
}
