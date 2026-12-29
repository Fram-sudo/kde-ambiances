// Flux RSS (adresse dans Réglages > Général). Clic = ouvrir l'article.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var items: []
    readonly property string url: { r.cc.dataRev; return r.cc.store.rss || "" }
    function refresh() {
        if (!url) return
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== 4 || x.status !== 200) return
            const t = x.responseText, out = []
            const re = /<(item|entry)[\s>][\s\S]*?<title[^>]*>([\s\S]*?)<\/title>[\s\S]*?(?:<link[^>]*?href="([^"]+)"|<link>([\s\S]*?)<\/link>)/g
            let m; while ((m = re.exec(t)) && out.length < 10) out.push({ title: m[2].replace(/<!\[CDATA\[|\]\]>/g, "").replace(/&amp;/g, "&").replace(/&#039;|&apos;/g, "'").replace(/&quot;/g, '"').trim(), link: (m[3] || m[4] || "").trim() })
            r.items = out
        }
        x.open("GET", url); x.send()
    }
    onUrlChanged: refresh()
    Timer { interval: 900000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    TileHead { id: head; cc: r.cc; icon: "rss"; text: "RSS" }
    Grid {
        y: head.height + 6; width: parent.width; height: parent.height - y
        columns: r.tile.cs >= 6 ? 2 : 1; spacing: 5
        Repeater {
            model: r.items.slice(0, Math.floor((r.height - 24) / 31) * (r.tile.cs >= 6 ? 2 : 1))
            delegate: Rectangle {
                required property var modelData
                width: (parent.width - (parent.columns - 1) * 5) / parent.columns; height: 26; radius: 8; color: ma.containsMouse ? r.cc.t.track : r.cc.t.surf
                Relief { cc: r.cc; pressed: ma.pressed }
                Label { x: 8; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 13.5; text: modelData.title; width: parent.width - 16 }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { r.cc.requestClose(); Qt.openUrlExternally(modelData.link) } }
            }
        }
    }
}
