// Étiquette d'un élément du centre de contrôle : ce que dit la bulle quand le curseur s'y pose.
// À placer dans l'élément. text : ce que c'est ; sub : ce qu'il fait. whole : grand élément (une tuile),
// la bulle se met alors près du curseur. Voir « bulles » dans ControlCentre.qml.
import QtQuick

Item {
    property string text: ""
    property string sub: ""
    property bool whole: false
    readonly property bool isHint: true
    visible: false
}
