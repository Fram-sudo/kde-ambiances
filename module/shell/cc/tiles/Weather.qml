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
    readonly property string city: (r.cc.backend.config.city || "Paris")
    function icon(code) { return code <= 1 ? "sun" : code <= 3 ? "sunset" : code >= 95 ? "zap" : code >= 51 ? "rss" : "moon" }
    function get(url, cb) { const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState === 4 && x.status === 200) { try { cb(JSON.parse(x.responseText)) } catch (e) {} } }; x.open("GET", url); x.send() }
    function refresh() {
        if (Config.cityLat || Config.cityLon) {
            r.place = r.city
            get("https://api.open-meteo.com/v1/forecast?latitude=" + Config.cityLat + "&longitude=" + Config.cityLon + "&current=temperature_2m,weather_code&daily=weather_code,temperature_2m_max&forecast_days=4&timezone=auto", w => {
                r.cur = w.current; r.days = (w.daily.time || []).slice(1).map((d, i) => ({ d: d, code: w.daily.weather_code[i + 1], t: Math.round(w.daily.temperature_2m_max[i + 1]) }))
            })
            return
        }
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&language=fr&name=" + encodeURIComponent(r.city), g => {
            const c = (g.results || [])[0]; if (!c) return
            r.place = c.name
            get("https://api.open-meteo.com/v1/forecast?latitude=" + c.latitude + "&longitude=" + c.longitude + "&current=temperature_2m,weather_code&daily=weather_code,temperature_2m_max&forecast_days=4&timezone=auto", w => {
                r.cur = w.current; r.days = (w.daily.time || []).slice(1).map((d, i) => ({ d: d, code: w.daily.weather_code[i + 1], t: Math.round(w.daily.temperature_2m_max[i + 1]) }))
            })
        })
    }
    onCityChanged: refresh()
    Connections { target: Config; function onCityLatChanged() { r.refresh() } }
    Timer { interval: 1800000; repeat: true; running: true; triggeredOnStart: true; onTriggered: r.refresh() }
    readonly property bool tiny: tile.cs === 1
    Row {
        anchors.centerIn: r.tile.cs === 2 ? parent : undefined
        anchors.left: r.tile.cs === 3 ? parent.left : undefined
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        Icon { name: r.cur ? r.icon(r.cur.weather_code) : "sun"; size: r.tiny ? 22 : 32; stroke: 1.7; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; display: true; bold: true; px: r.tiny ? 18 : 22; text: r.cur ? Math.round(r.cur.temperature_2m) + "°C" : "--°C" }
            Label { visible: !r.tiny; cc: r.cc; muted: true; px: 11; text: r.place || r.city; elide: Text.ElideNone }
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
