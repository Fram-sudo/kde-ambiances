// Effet KWin : après le déverrouillage, les panneaux arrivent en glissant (barre du haut, dock du bas),
// pendant que l'écran de verrouillage se dissout. Une seule entrée, pas de deuxième fondu.
function enter() {
    const screenH = effects.virtualScreenSize.height;
    effects.stackingOrder.forEach(function (w) {
        if (!w.dock) return;
        const top = w.y < screenH / 2;
        animate({
            window: w,
            duration: 700,
            delay: top ? 60 : 200,
            curve: QEasingCurve.OutCubic,
            animations: [
                { type: Effect.Translation, from: { value1: 0, value2: top ? -(w.height + 20) : (w.height + 30) }, to: { value1: 0, value2: 0 } },
                { type: Effect.Opacity, from: 0.0, to: 1.0 }
            ]
        });
    });
}
effects.screenLockingChanged.connect(function (locked) { if (!locked) enter(); });
