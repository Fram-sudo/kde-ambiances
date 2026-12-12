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
    property bool ready: false
    enabled: false                       // les clics et le clic droit vont au bureau, pas à la page
    backgroundColor: "transparent"
    settings.localContentCanAccessFileUrls: true
    settings.showScrollBars: false
    settings.focusOnNavigationEnabled: false
    settings.playbackRequiresUserGesture: true
    url: Qt.resolvedUrl("scene/index.html") + "?a=" + ambiance + "&m=" + mode + "&f=" + encodeURIComponent(font)
    onUrlChanged: ready = false
    onTitleChanged: if (title.indexOf("ready:" + ambiance + ":") === 0) { ready = true; web.runJavaScript("window.ambPause(" + paused + ")") }
    // en pause (fenêtre agrandie, plein écran, verrouillage) : l'animation s'arrête tout de suite, le
    // moteur web est gelé après 2 s (plus rien ne tourne), et libéré après 1 min (mémoire rendue).
    // Au retour, l'image fixe est dessous le temps que la scène se recharge.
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
    onLifecycleStateChanged: if (lifecycleState === WebEngineView.LifecycleState.Active && ready && !paused) web.runJavaScript("window.ambPause(false)")
    Timer { id: resumeT; interval: 250; onTriggered: if (web.ready && !web.paused) web.runJavaScript("window.ambPause(false)") }
    Timer { id: freezeT; interval: 2000; onTriggered: if (web.paused) { web.visible = false; web.lifecycleState = WebEngineView.LifecycleState.Frozen } }   // caché d'abord : Qt ne gèle qu'une page invisible
    Timer { id: discardT; interval: 60000; onTriggered: if (web.paused) { web.ready = false; web.visible = false; web.lifecycleState = WebEngineView.LifecycleState.Discarded } }
    onContextMenuRequested: (request) => request.accepted = true
}
