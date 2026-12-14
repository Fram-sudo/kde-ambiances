.pragma library
function J(o) { return JSON.stringify(o) }
var hw = { user: { firstName: "Alex", login: "alex" }, apps: { steam: true, obs: true, discord: true, firefox: true, kdeconnect: true, gamemode: true, mangohud: true, discordCmd: "discord" },
  battery: false, fans: [{ label: "CPU" }], ddc: true, gamepad: false, cpu: { model: "AMD Ryzen 7 9850X3D", sensor: "k10temp" }, gpus: [{ vendor: "AMD", model: "Radeon RX 9070 XT" }] }
var table = [
  ["ambiance-helper state", J({ ambiance: "lofi", mode: "normal", modes: {}, hardware: hw, agendaConfigured: true, lang: "fr" })],
  ["ambiance-helper sys", J({ kernel: "6.17.9-2-cachyos", uptime: 2 * 3600 + 14 * 60, plasma: "6.5.4", session: "wayland" })],
  ["ambiance-helper profile$", J({ profile: "balanced", available: true })],
  ["ambiance-helper devices", J([{ kind: "mouse", model: "Souris sans fil", pct: 76, state: "discharging" }, { kind: "headset", model: "Casque", pct: 54, state: "discharging" }, { kind: "gaming-input", model: "Manette", pct: 90, state: "charging" }])],
  ["ambiance-helper wifi$", J({ on: true, wired: false, networks: [{ active: true, ssid: "Maison", signal: 82, secure: true, known: true }, { active: false, ssid: "Voisin-5G", signal: 40, secure: true, known: false }] })],
  ["ambiance-helper bt$", J({ available: true, on: true, devices: [{ mac: "AA", name: "Casque", connected: true, icon: "audio-headset" }, { mac: "BB", name: "Manette", connected: false, icon: "input-gaming" }] })],
  ["ambiance-helper night$", J({ on: false })],
  ["ambiance-helper dnd$", J({ on: false })],
  ["ambiance-helper volume", J({ sink: 0.62, source: 0.8 })],
  ["ambiance-helper ddc-get", J({ brightness: 70, contrast: 50 })],
  ["ambiance-helper phone$", J({ connected: true, id: "p1", name: "Téléphone", battery: 68 })],
  ["ambiance-helper nosleep$", J({ blocked: false })],
  ["ambiance-helper vpn$", J([])],
  ["ambiance-helper tz", J({ "Europe/Paris": 60, "Asia/Tokyo": 540, "America/New_York": -300, "Africa/Bamako": 0 })],
  ["ambiance-helper sleep-status", J({ lock: 5, screenOff: 10, suspend: 30, blockers: [] })],
  ["ambiance-helper sensors", J({ temps: [{ label: "CPU", c: 47 }, { label: "GPU", c: 42 }, { label: "GPU point chaud", c: 55 }, { label: "VRAM", c: 50 }, { label: "NVMe nvme0", c: 38 }], fans: [{ label: "CPU", rpm: 820 }, { label: "Boîtier 1", rpm: 640 }, { label: "Boîtier 2", rpm: 650 }], disks: [{ dev: "/dev/nvme0n1p2", mount: "/", size: 1998 * 1073741824, used: 412 * 1073741824 }, { dev: "/dev/nvme1n1p1", mount: "/run/media/alex/Jeux", size: 1863 * 1073741824, used: 1120 * 1073741824 }] })],
  ["ambiance-helper procs", J([{ pid: 2210, name: "firefox", cpu: 3.4, rssMb: 980, nice: 0 }, { pid: 1830, name: "plasmashell", cpu: 1.2, rssMb: 410, nice: 0 }, { pid: 1700, name: "kwin_wayland", cpu: 1.1, rssMb: 260, nice: 0 }, { pid: 3011, name: "spotify", cpu: 0.9, rssMb: 380, nice: 0 }, { pid: 2950, name: "Discord", cpu: 0.6, rssMb: 520, nice: 0 }, { pid: 1902, name: "qs", cpu: 0.4, rssMb: 180, nice: 0 }])],
  ["ambiance-helper updates", J({ repo: 14, aur: 2, helper: "paru" })],
  ["ambiance-helper ping", J({ ms: 12 })],
  ["ambiance-helper steam", J({ running: true, games: [] })],
  ["ambiance-helper clipboard", J(["https://github.com/Fram-sudo/kde-ambiances", "Rendez-vous à 18 h devant la gare", "sudo pacman -Syu"])],
  ["ambiance-helper (agenda|rss)-check", J({ ok: true, count: 12 })],
  ["ambiance-helper ics", J({ configured: true, events: [] })],
  ["\\.face\\.icon", ""],
  ["ambiance default", "lofi"],
  ["http https://api.open-meteo.com", J({ current: { temperature_2m: 9.4, weather_code: 2 }, daily: { time: ["a", "2026-12-15", "2026-12-16", "2026-12-17"], weather_code: [2, 1, 3, 61], temperature_2m_max: [10, 11, 8, 7] } })]
]
function E(id, name, icon, comment, cats) { return { id: id, name: name, icon: icon, comment: comment || "", genericName: comment || "", categories: cats || [], keywords: [], noDisplay: false, command: [id], actions: [], execute: function () {} } }
var apps = [E("firefox", "Firefox", "firefox", "Navigateur web"), E("org.kde.dolphin", "Dolphin", "org.kde.dolphin", "Fichiers"), E("discord", "Discord", "discord", "Messagerie"),
  E("org.kde.konsole", "Konsole", "org.kde.konsole", "Terminal"), E("spotify", "Spotify", "spotify", "Musique"), E("steam", "Steam", "steam", "Jeux"),
  E("com.obsproject.Studio", "OBS Studio", "com.obsproject.Studio", "Enregistrement"), E("org.kde.kate", "Kate", "org.kde.kate", "Éditeur"), E("systemsettings", "Paramètres système", "systemsettings", "Configuration")]
