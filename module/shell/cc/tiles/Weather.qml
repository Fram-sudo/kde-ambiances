// Météo Open-Meteo (sans compte). Ville réglable dans Réglages > Général.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property var cur: null
    property var days: []
    property string place: ""
    // toujours la ville choisie dans Réglages > Général (jamais une ville par défaut)
    readonly property string city: Config.cityLabel || Config.city || ""
    readonly property bool hasPlace: !!(Config.cityLat || Config.cityLon) || !!Config.city
    function icon(code) { return code <= 1 ? "sun" : code <= 3 ? "sunset" : code >= 95 ? "zap" : code >= 51 ? "rss" : "moon" }
    property int req: 0     // seule la dernière demande compte (une réponse en retard est ignorée)
    function get(url, cb) { const n = r.req; const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState === 4 && x.status === 200 && n === r.req) { try { cb(JSON.parse(x.responseText)) } catch (e) {} } }; x.open("GET", url); x.send() }
    function forecast(lat, lon) {
        get("https://api.open-meteo.com/v1/forecast?latitude=" + lat + "&longitude=" + lon + "&current=temperature_2m,weather_code&daily=weather_code,temperature_2m_max&forecast_days=4&timezone=auto", w => {
            r.cur = w.current; r.days = (w.daily.time || []).slice(1).map((d, i) => ({ d: d, code: w.daily.weather_code[i + 1], t: Math.round(w.daily.temperature_2m_max[i + 1]) }))
        })
    }
    function refresh() {
        if (!Config.loaded) return
        r.req++
        r.cur = r.cur && r.place === r.city ? r.cur : null
        if (Config.cityLat || Config.cityLon) { r.place = r.city; r.forecast(Config.cityLat, Config.cityLon); return }
        if (!Config.city) { r.place = ""; r.cur = null; r.days = []; return }
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&language=fr&name=" + encodeURIComponent(Config.city), g => {
            const c = (g.results || [])[0]; if (!c) return
            r.place = c.name; r.forecast(c.latitude, c.longitude)
        })
    }
    Connections { target: Config
        function onLoadedChanged() { r.refresh() }
        function onCityLatChanged() { r.refresh() }
        function onCityLonChanged() { r.refresh() }
        function onCityChanged() { r.refresh() } }
    Timer { interval: 1800000; repeat: true; running: true; triggeredOnStart: true; onTriggered: r.refresh() }
    readonly property bool tiny: tile.cs === 1
    Row {
        anchors.centerIn: r.tile.cs <= 2 ? parent : undefined
        anchors.left: r.tile.cs >= 3 ? parent.left : undefined
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        Icon { name: r.cur ? r.icon(r.cur.weather_code) : "sun"; size: r.tiny ? 22 : 32; stroke: 1.7; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; display: true; bold: true; px: r.tiny ? 18 : 22; text: r.cur ? Math.round(r.cur.temperature_2m) + "°C" : "--°C" }
            Label { visible: !r.tiny; cc: r.cc; muted: true; px: 11; text: r.hasPlace ? (r.place || r.city) : r.cc.tr("Choisis ta ville dans les réglages", "Pick your city in settings"); elide: Text.ElideNone }
        }
    }
    Row {
        visible: r.tile.cs >= 3
        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Repeater { model: r.days
            delegate: Column { required property var modelData; spacing: 1
                Label { cc: r.cc; muted: true; px: 10; text: new Date(modelData.d).toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "ddd"); anchors.horizontalCenter: parent.horizontalCenter }
                Icon { name: r.icon(modelData.code); size: 15; color: r.cc.t.tx; anchors.horizontalCenter: parent.horizontalCenter }
                Label { cc: r.cc; bold: true; px: 11; text: modelData.t + "°"; anchors.horizontalCenter: parent.horizontalCenter } } }
    }
}
