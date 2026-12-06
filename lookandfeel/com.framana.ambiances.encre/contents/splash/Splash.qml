import QtQuick

// Écran de chargement de KDE : une couleur unie, celle de l'ambiance. L'accueil de la coque
// (« Bonjour … ») prend le relais sur la même couleur, sans que la transition se voie.
Rectangle {
    id: root
    color: "#f3eee3"
    property int stage
}
