// Fond animé : la scène de l'ambiance (scene/index.html) dans un moteur web, au-dessus de l'image fixe.
// Isolé dans son propre fichier : si QtWebEngine manque (paquet qt6-webengine), seul ce fichier échoue
// et l'image fixe reste affichée.
import QtQuick
import QtWebEngine

WebEngineView {
    id: web
    property string ambiance: "sakura"
    property string mode: "anim"
    property string font: "sans-serif"
    property bool paused: false
    property bool hold: false            // centre de contrôle ouvert : l'image s'arrête, rien n'est caché ni déchargé
    readonly property bool still: paused || hold
    property bool ready: false
    enabled: false                       // les clics et le clic droit vont au bureau, pas à la page
    backgroundColor: "transparent"
    settings.localContentCanAccessFileUrls: true
    settings.showScrollBars: false
    settings.focusOnNavigationEnabled: false
    settings.playbackRequiresUserGesture: true
    url: Qt.resolvedUrl("scene/index.html") + "?a=" + ambiance + "&m=" + mode + "&f=" + encodeURIComponent(font)
    onUrlChanged: ready = false
    onTitleChanged: if (title.indexOf("ready:" + ambiance + ":") === 0) { ready = true; web.runJavaScript("window.ambPause(" + still + ")") }
    // en pause (fenêtre agrandie, plein écran, verrouillage) : l'animation s'arrête tout de suite, le
    // moteur web est gelé après 2 s (plus rien ne tourne), et libéré après 5 min (mémoire rendue).
    // Au retour, l'image fixe est dessous le temps que la scène se recharge.
    onHoldChanged: if (ready && !paused) web.runJavaScript("window.ambPause(" + hold + ")")
    onPausedChanged: {
        if (paused) { if (ready) web.runJavaScript("window.ambPause(true)"); freezeT.restart(); discardT.restart() }
        else {
            freezeT.stop(); discardT.stop()
            // la page doit être réveillée AVANT de lui dire de repartir : une page gelée n'exécute rien,
            // et l'ordre « repars » se perdait (fond figé après « Afficher le bureau », par exemple)
            if (web.lifecycleState === WebEngineView.LifecycleState.Discarded) { web.ready = false; web.visible = true; web.lifecycleState = WebEngineView.LifecycleState.Active; web.reload() }
            else { web.visible = true; web.lifecycleState = WebEngineView.LifecycleState.Active; resumeT.restart() }
        }
    }
    // relance l'animation une fois la page vraiment active (et encore une fois un peu après, par sécurité)
    onLifecycleStateChanged: if (lifecycleState === WebEngineView.LifecycleState.Active && ready && !still) web.runJavaScript("window.ambPause(false)")
    Timer { id: resumeT; interval: 250; onTriggered: if (web.ready && !web.still) web.runJavaScript("window.ambPause(false)") }
    Timer { id: freezeT; interval: 2000; onTriggered: if (web.paused) { web.visible = false; web.lifecycleState = WebEngineView.LifecycleState.Frozen } }   // caché d'abord : Qt ne gèle qu'une page invisible
    Timer { id: discardT; interval: 300000; onTriggered: if (web.paused) { web.ready = false; web.visible = false; web.lifecycleState = WebEngineView.LifecycleState.Discarded } }
    // ---- garde : le bureau se dessine mais la scène n'avance plus ? On la réveille, puis on la recharge.
    // (le moteur web peut perdre le fil après un verrouillage, une veille ou un changement d'écran)
    property int stuck: 0
    property int n0: -1
    property bool answered: false
    function again(why) { console.warn("ambiances: fond relancé (" + why + ")"); web.stuck = 0; web.ready = false; web.visible = true; web.lifecycleState = WebEngineView.LifecycleState.Active; web.reload() }
    onRenderProcessTerminated: (status, code) => { web.ready = false; if (status !== WebEngineView.NormalTerminationStatus) crashT.restart() }
    Timer { id: crashT; interval: 800; onTriggered: if (!web.paused) web.again("moteur web arrêté"); else web.lifecycleState = WebEngineView.LifecycleState.Discarded }
    FrameAnimation { id: drawn; property int n: 0; running: probeT.running; onTriggered: n++ }
    // vérifier force le bureau à se dessiner à pleine vitesse un instant : souvent au début et après une pause, rarement ensuite
    property int good: 0
    onStillChanged: good = 0
    Timer { id: watchT; interval: web.good < 3 ? 3000 : 20000; repeat: true; running: web.ready && !web.still
        onTriggered: { web.answered = false; web.n0 = -1; drawn.n = 0; web.runJavaScript("window.ambBeat()", v => { if (!web.answered) web.n0 = v }); probeT.restart() } }
    Timer { id: probeT; interval: 900; onTriggered: {
        if (!web.ready || web.still) return
        web.answered = true
        const seen = drawn.n >= 15, a = web.n0      // le bureau caché ne se dessine pas : là, ne rien conclure
        let back = false
        web.runJavaScript("window.ambBeat()", v => { back = true; if (web.still || !web.ready) return; if (!seen || (a >= 0 && v > a + 2)) { web.stuck = 0; web.good++; return } web.wake() })
        lateT.check = () => { if (!back && seen && web.ready && !web.still) web.wake() }; lateT.restart() } }
    Timer { id: lateT; property var check: null; interval: 1500; onTriggered: if (check) check() }
    function wake() {
        stuck++; good = 0
        if (stuck >= 3) { again("figé"); return }
        console.warn("ambiances: fond réveillé (" + stuck + ")")
        web.visible = false; showT.restart()
    }
    Timer { id: showT; interval: 60; onTriggered: if (!web.paused) { web.visible = true; web.lifecycleState = WebEngineView.LifecycleState.Active; web.runJavaScript("window.ambPause(true); window.ambPause(" + web.hold + ")") } }
    // page jamais prête (chargement raté au démarrage) : deux nouveaux essais
    property int tries: 0
    Timer { interval: 25000; running: !web.ready && !web.paused && web.tries < 2; onTriggered: { web.tries++; web.again("pas chargé") } }
    onReadyChanged: if (ready) tries = 0
    onContextMenuRequested: (request) => request.accepted = true
}
