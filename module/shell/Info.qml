pragma Singleton
// Petites données partagées par la pastille du milieu, le bandeau d'accueil, l'écran verrouillé :
// météo (Open-Meteo), prochain rendez-vous, durée d'allumage. Une seule demande pour tout le monde.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: inf
    property var cur: null            // { t, code, wind, clouds, sight }
    property var hours: []            // [{ h, t, code, wind, clouds, sight }] prochaines heures, toutes les trois heures
    property var ahead: []            // [{ h, code }] heure par heure, les 15 prochaines
    property real shift: 0            // la ville est peut-être dans un autre fuseau que le PC, en heures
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
        if (code >= 51 && code <= 55) return T("bruine", "drizzle")
        if (code === 56 || code === 57 || code === 66 || code === 67) return T("pluie verglaçante", "freezing rain")
        if (code >= 80 && code <= 82) return T("averses", "showers")
        if (code === 85 || code === 86) return T("averses de neige", "snow showers")
        if (code === 96 || code === 99) return T("orage de grêle", "hailstorm")
        return code <= 1 ? T("ciel dégagé", "clear") : code <= 3 ? T("ciel voilé", "partly cloudy") : code <= 48 ? T("brouillard", "fog")
             : code >= 95 ? T("orage", "storm") : code >= 71 && code <= 77 ? T("neige", "snow") : T("pluie", "rain")
    }
    function clock(s) { const m = /^(\d+):(\d+)/.exec(s || ""); return m ? +m[1] + m[2] / 60 : 0 }      // "08:33" → 8.55
    // le temps qu'il fait, pour le petit ciel de la pastille, de 0 à 1 :
    // [nuages, pluie, neige, brume, orage, vent, brouillard, bruine, grêle, verglas, canicule, arc-en-ciel]
    readonly property var scene: cur ? sceneOf(cur) : [0.25, 0, 0, 0, 0, 0.05, 0, 0, 0, 0, 0, 0]
    function sceneOf(w) {
        const c = w.code, wind = Math.max(0, Math.min(1, (w.wind - 15) / 35)), ice = c === 56 || c === 57 || c === 66 || c === 67 ? 1 : 0
        const rain = ({ 61: 0.5, 63: 0.8, 65: 1, 66: 0.45, 67: 0.7, 80: 0.45, 81: 0.6, 82: 1, 95: 0.9 })[c] || 0
        const snow = ({ 71: 0.5, 73: 0.75, 75: 1, 77: 0.5, 85: 0.6, 86: 1 })[c] || 0
        if (c <= 3) {
            const mist = w.sight > 0 && w.sight < 5000 ? 0.8 : 0, heat = w.t >= 32 ? Math.min(1, 0.5 + (w.t - 32) / 8) : 0
            return [w.clouds >= 0 ? Math.max(0.04, w.clouds / 100) : [0.05, 0.22, 0.5, 1][c], 0, 0, mist, 0, wind, 0, 0, 0, 0, c < 3 ? heat : 0, 0]
        }
        if (c <= 48) return [0.04, 0, 0, 0, 0, wind, 1, 0, 0, 0, 0, 0]
        if (snow) return [0.85, 0, snow, 0.25, 0, wind, 0, 0, 0, 0, 0, 0]
        if (c === 96 || c === 99) return [1, 0.15, 0, 0, 0.5, wind, 0, 0, 1, 0, 0, 0]
        if (c >= 51 && c <= 57) return [0.9, 0, 0, 0.3, 0, wind, 0, c === 51 ? 0.7 : 1, 0, ice, 0, 0]
        // averses : le soleil perce et l'arc-en-ciel sort, sauf ciel bouché ou grosse averse
        if ((c === 80 || c === 81) && !(w.clouds >= 90)) return [0.42, rain, 0, 0, 0, wind, 0, 0, 0, 0, 0, 1]
        return [c >= 95 ? 1 : 0.95, rain || 0.5, 0, 0.12, c >= 95 ? 1 : 0, wind, 0, 0, 0, ice, 0, 0]
    }
    function cityHour() { const d = new Date(); return (d.getHours() + d.getMinutes() / 60 + shift + 24) % 24 }
    // "20 h", "8 PM". plain : sans "minuit"
    function hh(h, plain) { return !h && !plain ? Config.tr("minuit", "midnight") : Config.use12h ? (h % 12 || 12) + (h < 12 ? " AM" : " PM") : h + (Config.fr ? " h" : ":00") }
    // ce qui va changer dans les prochaines heures, en quelques mots
    readonly property string change: {
        if (!cur || !ahead.length) return ""
        const T = Config.tr, kind = (c) => c >= 95 ? "o" : c >= 71 && c <= 77 || c === 85 || c === 86 ? "n" : c > 48 ? "p" : c > 3 ? "b" : "", name = { o: T("Orage", "Storm"), n: T("Neige", "Snow"), p: T("Pluie", "Rain"), b: T("Brouillard", "Fog") }
        const a = kind(cur.code), to = (x) => { const s = sky(x.code); return s[0].toUpperCase() + s.slice(1) + T(" vers ", " around ") + hh(x.h) }
        if (!a) { const x = ahead.find(x => kind(x.code)); return x ? to(x) : T("Pas de pluie prévue", "No rain expected") }
        const x = ahead.find(x => kind(x.code) !== a)
        return !x ? name[a] + T(" pour un moment", " for a while") : kind(x.code) && a !== "b" && kind(x.code) !== "b" ? to(x) : name[a] + T(" jusqu'à ", " until ") + hh(x.h)
    }
    property int req: 0
    function get(url, cb) { const n = inf.req; const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState === 4 && x.status === 200 && n === inf.req) { try { cb(JSON.parse(x.responseText)) } catch (e) {} } }; x.open("GET", url); x.send() }
    function refresh() {
        if (!Config.loaded || !hasCity) { inf.cur = null; return }
        inf.req++
        get("https://api.open-meteo.com/v1/forecast?latitude=" + Config.cityLat + "&longitude=" + Config.cityLon + "&current=temperature_2m,weather_code,wind_speed_10m,cloud_cover,visibility&hourly=temperature_2m,weather_code,wind_speed_10m,cloud_cover,visibility&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&forecast_days=4&timezone=auto", w => {
            inf.cur = { t: Math.round(w.current.temperature_2m), code: w.current.weather_code, wind: w.current.wind_speed_10m || 0, clouds: w.current.cloud_cover, sight: w.current.visibility || 0 }
            inf.shift = (w.utc_offset_seconds || 0) / 3600 + new Date().getTimezoneOffset() / 60
            if (w.timezone && w.timezone !== "GMT") Config.cityTz = w.timezone
            if (w.daily && w.daily.temperature_2m_min) { inf.tMin = Math.round(w.daily.temperature_2m_min[0]); inf.tMax = Math.round(w.daily.temperature_2m_max[0])
                inf.sunrise = String(w.daily.sunrise[0]).slice(11, 16); inf.sunset = String(w.daily.sunset[0]).slice(11, 16)
                inf.days = w.daily.time.slice(1).map((d, i) => ({ d: d, code: w.daily.weather_code[i + 1], t: Math.round(w.daily.temperature_2m_max[i + 1]) })) }
            if (w.hourly) { const now = String(w.current.time || "").slice(0, 13); let i = w.hourly.time.findIndex(t => t.slice(0, 13) === now); if (i < 0) i = 0
                inf.hours = [3, 6, 9, 12, 15].map(k => ({ h: String(w.hourly.time[i + k] || "").slice(11, 13), t: Math.round(w.hourly.temperature_2m[i + k]), code: w.hourly.weather_code[i + k], wind: w.hourly.wind_speed_10m[i + k] || 0, clouds: w.hourly.cloud_cover[i + k], sight: w.hourly.visibility[i + k] || 0 })).filter(x => x.h)
                inf.ahead = w.hourly.time.slice(i + 1, i + 16).map((t, k) => ({ h: +String(t).slice(11, 13), code: w.hourly.weather_code[i + 1 + k] })) }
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
