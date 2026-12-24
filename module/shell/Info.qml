pragma Singleton
// Petites données partagées par la pastille du milieu, le bandeau d'accueil, l'écran verrouillé :
// météo (Open-Meteo), prochain rendez-vous, durée d'allumage. Une seule demande pour tout le monde.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: inf
    property var cur: null            // { t, code }
    property var hours: []            // [{ h, t, code }] prochaines heures
    property var days: []             // [{ d, code, t }] les 3 jours suivants
    property int tMin: 0
    property int tMax: 0
    property string sunrise: ""       // "08:33"
    property string sunset: ""
    readonly property string city: Config.cityLabel ? Config.cityLabel.split(",")[0] : Config.city
    readonly property bool hasCity: !!(Config.cityLat || Config.cityLon)
    function icon(code, night) { return code <= 1 ? (night ? "moon" : "sun") : code === 2 ? "partly" : code === 3 ? "cloud" : code <= 48 ? "fog" : code >= 95 ? "zap" : code >= 71 && code <= 77 || code === 85 || code === 86 ? "snow" : "rain" }
    function sky(code) {
        const T = Config.tr
        return code <= 1 ? T("ciel dégagé", "clear") : code <= 3 ? T("ciel voilé", "partly cloudy") : code <= 48 ? T("brouillard", "fog")
             : code >= 95 ? T("orage", "storm") : code >= 71 && code <= 77 ? T("neige", "snow") : T("pluie", "rain")
    }
    property int req: 0
    function get(url, cb) { const n = inf.req; const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState === 4 && x.status === 200 && n === inf.req) { try { cb(JSON.parse(x.responseText)) } catch (e) {} } }; x.open("GET", url); x.send() }
    function refresh() {
        if (!Config.loaded || !hasCity) { inf.cur = null; return }
        inf.req++
        get("https://api.open-meteo.com/v1/forecast?latitude=" + Config.cityLat + "&longitude=" + Config.cityLon + "&current=temperature_2m,weather_code&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&forecast_days=4&timezone=auto", w => {
            inf.cur = { t: Math.round(w.current.temperature_2m), code: w.current.weather_code }
            if (w.daily && w.daily.temperature_2m_min) { inf.tMin = Math.round(w.daily.temperature_2m_min[0]); inf.tMax = Math.round(w.daily.temperature_2m_max[0])
                inf.sunrise = String(w.daily.sunrise[0]).slice(11, 16); inf.sunset = String(w.daily.sunset[0]).slice(11, 16)
                inf.days = w.daily.time.slice(1).map((d, i) => ({ d: d, code: w.daily.weather_code[i + 1], t: Math.round(w.daily.temperature_2m_max[i + 1]) })) }
            if (w.hourly) { const now = String(w.current.time || "").slice(0, 13); let i = w.hourly.time.findIndex(t => t.slice(0, 13) === now); if (i < 0) i = 0
                inf.hours = [3, 6, 9, 12, 15].map(k => ({ h: String(w.hourly.time[i + k] || "").slice(11, 13), t: Math.round(w.hourly.temperature_2m[i + k]), code: w.hourly.weather_code[i + k] })).filter(x => x.h) }
        })
    }
    Connections { target: Config
        function onLoadedChanged() { inf.refresh() }
        function onCityLatChanged() { inf.refresh() }
        function onCityLonChanged() { inf.refresh() } }
    Timer { interval: 1800000; repeat: true; running: true; triggeredOnStart: true; onTriggered: { inf.refresh(); icsProc.running = true } }

    // prochain rendez-vous (agenda iCal)
    property var events: []
    property date now: new Date()
    Timer { interval: 30000; repeat: true; running: true; onTriggered: inf.now = new Date() }
    readonly property var next: { const n = inf.now.getTime(); return events.filter(e => new Date(e.start).getTime() > n).sort((a, b) => new Date(a.start) - new Date(b.start))[0] || null }
    function when(e) {
        if (!e) return ""
        const d = new Date(e.start), a = new Date(); const day = x => new Date(x.getFullYear(), x.getMonth(), x.getDate()).getTime()
        const k = Math.round((day(d) - day(a)) / 86400000), h = e.allDay ? "" : ", " + Qt.formatTime(d, Config.use12h ? "h:mm AP" : "HH:mm")
        return (k === 0 ? Config.tr("Aujourd'hui", "Today") : k === 1 ? Config.tr("Demain", "Tomorrow") : d.toLocaleDateString(Qt.locale(Config.fr ? "fr_FR" : "en_GB"), "ddd d MMM")) + h
    }
    Process { id: icsProc; command: [ShellState.bin + "ambiance-helper", "ics"]
        stdout: StdioCollector { onStreamFinished: { try { inf.events = JSON.parse(text).events || [] } catch (e) {} } } }

    // durée d'allumage
    property double bootAt: 0
    Process { running: true; command: ["sh", "-c", "date -d \"$(uptime -s)\" +%s"]
        stdout: StdioCollector { onStreamFinished: inf.bootAt = (parseInt(text) || 0) * 1000 } }
    readonly property string uptime: {
        if (!bootAt) return ""
        const m = Math.max(0, Math.floor((now.getTime() - bootAt) / 60000)), d = Math.floor(m / 1440), h = Math.floor(m / 60) % 24
        return (d ? d + Config.tr(" j ", " d ") : "") + h + " h " + String(m % 60).padStart(2, "0")
    }
    function night(h) { const s = parseInt(sunset) || 21, r = parseInt(sunrise) || 7; return h >= s || h < r }
    readonly property string hello: { const h = now.getHours(); return h < 5 ? Config.tr("Bonne nuit", "Good night") : h < 18 ? Config.tr("Bonjour", "Hello") : Config.tr("Bonsoir", "Good evening") }
    property string firstName: ""
    Process { running: true; command: ["sh", "-c", 'n=$(getent passwd "$USER" | cut -d: -f5 | cut -d, -f1 | awk "{print \\$1}"); [ -n "$n" ] || n="$USER"; printf "%s" "$n"']
        stdout: StdioCollector { onStreamFinished: { const n = text.trim(); inf.firstName = n ? n.charAt(0).toUpperCase() + n.slice(1) : "" } } }
}
