// Valeur qui glisse vers sa cible à chaque image de l'écran (montée rapide, descente plus douce).
// Pour les barres du son : rien ne saute, quel que soit le rythme d'arrivée des niveaux.
// Ne tourne que tant que la valeur n'a pas rejoint sa cible.
import QtQuick

Item {
    id: gl
    property real target: 0
    property real value: 0
    property real up: 28        // vitesse de montée
    property real down: 9       // vitesse de descente
    visible: false
    FrameAnimation {
        running: Math.abs(gl.target - gl.value) > 0.0005
        onTriggered: {
            const dt = Math.min(0.05, frameTime)
            const r = gl.target > gl.value ? gl.up : gl.down
            gl.value += (gl.target - gl.value) * (1 - Math.exp(-r * dt))
        }
    }
}
