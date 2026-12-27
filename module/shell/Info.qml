pragma Singleton
// Petites données partagées par la pastille du milieu, le bandeau d'accueil, l'écran verrouillé :
// météo (Open-Meteo), prochain rendez-vous, durée d'allumage. Une seule demande pour tout le monde.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: inf
    property var cur: null            // { t, code, wind, clouds, sight }
    property var hourly: []           // heure par heure sur cinq jours : [{ h, t, f (ressenti), code, wind, clouds, sight, mm, pc (% de pluie), snow (au sol) }]
    property int at0: 0               // où on en était à la dernière réponse…
    property double at0Ms: 0
    readonly property int at: Math.max(0, Math.min(hourly.length - 24, at0 + Math.floor((now.getTime() - at0Ms) / 3600000)))      // … et maintenant, même si Internet est coupé depuis
    property var suns: []             // [{ up, down }] lever et coucher, jour par jour
    property real shift: 0            // la ville est peut-être dans un autre fuseau que le PC, en heures
    property var days: []             // [{ d, code, t, m }] les 3 jours suivants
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
    function wet(c) { return c >= 95 ? "o" : c >= 71 && c <= 77 || c === 85 || c === 86 ? "n" : c > 48 ? "p" : c > 3 ? "b" : "" }      // orage, neige, pluie, brouillard, rien
    // les 24 heures à montrer : 0 = à partir de maintenant, 1 à 3 = les jours suivants
    function plan(d) {
        if (hourly.length < 48) return []
        if (d) return hourly.slice(d * 24 + 1, d * 24 + 25)
        const a = hourly.slice(at, at + 24)
        if (cur && at === at0) a[0] = Object.assign({}, a[0], cur)
        return a
    }
    // ce qui va changer, en quelques mots
    function change(A, d) {
        if (!A.length) return ""
        const T = Config.tr, name = { o: T("Orage", "Storm"), n: T("Neige", "Snow"), p: T("Pluie", "Rain"), b: T("Brouillard", "Fog") }, big = (x) => { const s = sky(x.code); return s[0].toUpperCase() + s.slice(1) }
        const a = wet(A[0].code), to = (x) => big(x) + T(" vers ", " around ") + hh(x.h)
        if (d) {
            const w = A.filter(x => wet(x.code) && wet(x.code) !== "b")
            if (!w.length) return A.slice(0, 11).some(x => wet(x.code)) ? T("Brouillard le matin", "Fog in the morning") : T("Pas de pluie", "No rain")
            const x = w.reduce((m, v) => v.mm > m.mm ? v : m, w[0]), h = x.h
            return big(x) + (h < 6 ? T(" la nuit", " at night") : h < 12 ? T(" le matin", " in the morning") : h < 18 ? T(" l'après-midi", " in the afternoon") : T(" le soir", " in the evening"))
        }
        const x = A.find((x, i) => i && wet(x.code) !== a)
        if (!a) return x ? to(x) : T("Pas de pluie prévue", "No rain expected")
        return !x ? name[a] + T(" toute la journée", " all day") : wet(x.code) && a !== "b" && wet(x.code) !== "b" ? to(x) : name[a] + T(" jusqu'à ", " until ") + hh(x.h)
    }
    // [printemps, été, automne, hiver], de 0 à 1 : l'une glisse dans l'autre. À l'envers au sud, toujours l'été près de l'équateur
    readonly property var season: {
        const la = +Config.cityLat || 0; if (Math.abs(la) < 23.5) return [0, 1, 0, 0]
        const x = ((now.getMonth() + now.getDate() / 31) / 12 + (la < 0 ? 0.5 : 0)) % 1
        return [0.29, 0.54, 0.79, 0.04].map(c => { const d = Math.abs(x - c); return Math.max(0, Math.min(1, (0.16 - Math.min(d, 1 - d)) / 0.07)) })
    }
    property int req: 0
    function get(url, cb) { const n = inf.req; const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState === 4 && x.status === 200 && n === inf.req) { try { cb(JSON.parse(x.responseText)) } catch (e) {} } }; x.open("GET", url); x.send() }
    function refresh() {
        if (!Config.loaded || !hasCity) { inf.cur = null; return }
        inf.req++
        get("https://api.open-meteo.com/v1/forecast?latitude=" + Config.cityLat + "&longitude=" + Config.cityLon + "&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m,cloud_cover,visibility&hourly=temperature_2m,apparent_temperature,precipitation,precipitation_probability,snow_depth,weather_code,wind_speed_10m,cloud_cover,visibility&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&forecast_days=5&timezone=auto", w => {
            inf.cur = { t: Math.round(w.current.temperature_2m), f: Math.round(w.current.apparent_temperature), code: w.current.weather_code, wind: w.current.wind_speed_10m || 0, clouds: w.current.cloud_cover, sight: w.current.visibility || 0 }
            inf.shift = (w.utc_offset_seconds || 0) / 3600 + new Date().getTimezoneOffset() / 60
            if (w.timezone && w.timezone !== "GMT") Config.cityTz = w.timezone
            if (w.daily && w.daily.temperature_2m_min) { inf.tMin = Math.round(w.daily.temperature_2m_min[0]); inf.tMax = Math.round(w.daily.temperature_2m_max[0])
                inf.sunrise = String(w.daily.sunrise[0]).slice(11, 16); inf.sunset = String(w.daily.sunset[0]).slice(11, 16)
                inf.days = w.daily.time.slice(1, 4).map((d, i) => ({ d: d, code: w.daily.weather_code[i + 1], t: Math.round(w.daily.temperature_2m_max[i + 1]), m: Math.round(w.daily.temperature_2m_min[i + 1]) }))
                inf.suns = w.daily.sunrise.map((x, i) => ({ up: inf.clock(String(x).slice(11, 16)), down: inf.clock(String(w.daily.sunset[i]).slice(11, 16)) })) }
            if (w.hourly) { const H = w.hourly, now = String(w.current.time || "").slice(0, 13), n = H.time.length
                // la pluie est donnée pour l'heure écoulée : celle de 15 h est dans la case de 16 h
                inf.hourly = H.time.map((t, i) => { const k = Math.min(n - 1, i + 1), mm = +(H.precipitation || [])[k] || 0, pc = (H.precipitation_probability || [])[k]
                    return { h: +String(t).slice(11, 13), t: Math.round(H.temperature_2m[i]), f: Math.round((H.apparent_temperature || H.temperature_2m)[i]), code: H.weather_code[i] || 0, wind: H.wind_speed_10m[i] || 0, clouds: H.cloud_cover[i], sight: H.visibility[i] || 0, mm: mm, pc: pc === null || pc === undefined ? (mm > 0 ? 70 : 0) : pc, snow: ((H.snow_depth || [])[i] || 0) > 0.01 } })
                inf.at0 = Math.max(0, H.time.findIndex(t => t.slice(0, 13) === now)); inf.at0Ms = Math.floor(Date.now() / 3600000) * 3600000; inf.now = new Date() }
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
