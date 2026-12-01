// Pochette découpée proprement : ronde (radius = moitié) ou à coins arrondis, recadrée sans déformer.
// Dessinée au Canvas : marche avec toutes les cartes graphiques, sans effet spécial.
import QtQuick

Item {
    id: ra
    property string source: ""
    property real radius: width / 2
    readonly property bool ready: probe.status === Image.Ready && probe.implicitWidth > 0
    Image { id: probe; source: ra.source; visible: false; asynchronous: true; onStatusChanged: if (status === Image.Ready) cv.reload() }
    Canvas {
        id: cv
        anchors.fill: parent
        property string loaded: ""
        function reload() {
            if (!ra.source) return
            if (loaded && loaded !== ra.source) unloadImage(loaded)
            loaded = ra.source
            loadImage(ra.source)
            requestPaint()
        }
        onImageLoaded: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const c = getContext("2d")
            c.reset()
            if (!ra.ready || !isImageLoaded(loaded)) return
            const w = width, h = height, r = Math.min(ra.radius, w / 2, h / 2)
            c.save()
            c.beginPath()
            c.roundedRect(0, 0, w, h, r, r)
            c.closePath()
            c.clip()
            // recadrage « cover »
            const iw = probe.implicitWidth, ih = probe.implicitHeight
            const k = Math.max(w / iw, h / ih)
            const sw = w / k, sh = h / k
            c.drawImage(loaded, (iw - sw) / 2, (ih - sh) / 2, sw, sh, 0, 0, w, h)
            c.restore()
        }
    }
    Connections { target: ra; function onSourceChanged() { cv.reload() } }
}
