// Trois couleurs tirées de la pochette du morceau. L'image est redessinée en tout petit, puis lue.
import QtQuick
import ".."
import "MusicFx.js" as Fx

Canvas {
    id: c
    property string source: ""
    readonly property var none: [Theme.acc, Theme.t.at, Theme.t.mu].map(x => { const k = Qt.color(x); return [k.r * 255, k.g * 255, k.b * 255] })
    property var found: null
    // sans pochette : les couleurs de l'ambiance ; toujours adoucies et fondues dans la couleur de la pastille
    readonly property var cols: { const b = Qt.color(Theme.solid), bg = [b.r * 255, b.g * 255, b.b * 255]; return (found || none).map(k => Fx.calm(k, bg)) }
    width: 28; height: 28; opacity: 0.004           // il doit être « visible » pour que Qt le dessine
    renderStrategy: Canvas.Immediate
    property string held: ""
    function load() { if (held && held !== source) unloadImage(held); held = source; if (!source) { found = null; return } if (isImageLoaded(source)) requestPaint(); else { loadImage(source); late.restart() } }
    Timer { id: late; interval: 2500; onTriggered: if (c.source && !c.isImageLoaded(c.source)) c.found = null }      // pochette introuvable
    onSourceChanged: load()
    onAvailableChanged: if (available) load()
    onImageLoaded: requestPaint()
    onPaint: {
        if (!source || !isImageLoaded(source)) return
        const g = getContext("2d"); g.clearRect(0, 0, 28, 28); g.drawImage(source, 0, 0, 28, 28)
        try { found = Fx.palette(g.getImageData(0, 0, 28, 28).data) } catch (e) { found = null }
    }
}
