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
    onTitleChanged: if (title === "ready:" + ambiance) { ready = true; web.runJavaScript("window.ambPause(" + paused + ")") }
    onPausedChanged: if (ready) web.runJavaScript("window.ambPause(" + paused + ")")
    onContextMenuRequested: (request) => request.accepted = true
}
