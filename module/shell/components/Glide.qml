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
    property real acc: 0
    FrameAnimation {
        running: Math.abs(gl.target - gl.value) > 0.0005
        onTriggered: {
            gl.acc += Math.min(0.05, frameTime); if (gl.acc < 0.0155) return      // 60 par seconde au plus, même sur un écran à 165 Hz
            const dt = gl.acc; gl.acc = 0
            const r = gl.target > gl.value ? gl.up : gl.down
            gl.value += (gl.target - gl.value) * (1 - Math.exp(-r * dt))
        }
    }
}
