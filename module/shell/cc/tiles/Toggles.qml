// Raccourcis rapides. Clic = activer/couper. Clic droit = les mêmes options que KDE.
import QtQuick
import "../../components"
Grid {
    id: r
    anchors.fill: parent
    property var cc; property var tile
    property var wifi: ({ on: false, networks: [] })
    property var bt: ({ on: false, devices: [] })
    property bool night: false
    property bool dnd: false
    property bool micMuted: false
    property var vpns: []
    property bool noSleep: false
    property var phone: ({ connected: false })
    function refresh() {
        r.cc.helper("wifi", o => { if (o) r.wifi = o })
        r.cc.helper("bt", o => { if (o) r.bt = o })
        r.cc.helper("night", o => { if (o) r.night = !!o.on })
        r.cc.helper("dnd", o => { if (o) r.dnd = !!o.on })
        r.cc.helper("volume", o => { if (o) r.micMuted = !!o.source.muted })
        r.cc.helper("vpn", o => { if (o) r.vpns = o })
        r.cc.helper("nosleep", o => { if (o) r.noSleep = o.blocked })
        if ((r.cc.hw.apps || {}).kdeconnect !== false) r.cc.helper("phone", o => { if (o) r.phone = o })
    }
    Timer { interval: 4000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    function later() { refreshLater.restart() }
    Timer { id: refreshLater; interval: 900; onTriggered: r.refresh() }
    readonly property bool vpnOn: r.vpns.some(v => v.active)
    readonly property var tt: r.cc.tr
    // réseau protégé jamais utilisé : on demande le mot de passe ; sinon connexion directe. On dit si ça a marché.
    function connectWifi(n) {
        const go = (pw) => r.cc.helper("wifi-connect " + r.cc.q(n.ssid) + (pw ? " " + r.cc.q(pw) : ""), o => {
            r.cc.sh("notify-send -a Wi-Fi -i network-wireless " + r.cc.q(o && o.ok ? r.tt("Connecté à ", "Connected to ") + n.ssid : r.tt("Connexion impossible à ", "Couldn't connect to ") + n.ssid)
                    + (o && o.ok ? "" : " " + r.cc.q(r.tt("Mot de passe incorrect ou réseau trop faible", "Wrong password or weak signal"))))
            r.later()
        })
        if (n.secure && !n.known && !n.active) r.cc.askPassword(r.tt("Mot de passe de « ", "Password for \"") + n.ssid + r.tt(" »", "\""), go)
        else go("")
    }
    readonly property var items: [
        { k: "wifi", icon: "wifi", name: "Wi-Fi", on: r.wifi.on, flip: () => r.cc.helper("wifi-set " + (r.wifi.on ? "off" : "on"), r.later),
          menu: () => [{ sec: "Wi-Fi" }, { label: r.tt("Activer le Wi-Fi", "Enable Wi-Fi"), checked: r.wifi.on, action: () => r.cc.helper("wifi-set " + (r.wifi.on ? "off" : "on"), r.later) }, { sep: true }]
                .concat(r.wifi.networks.map(n => ({ label: n.ssid, icon: n.secure ? "lock" : "wifi", right: n.active ? r.tt("Connecté", "Connected") : n.signal + " %", checked: n.active, action: () => r.connectWifi(n) })))
                .concat([{ sep: true }, { label: r.tt("Se déconnecter", "Disconnect"), icon: "x", action: () => r.cc.helper("wifi-disconnect", r.later) }, { label: r.tt("Configurer le réseau…", "Configure network…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_networkmanagement") }]) },
        { k: "bt", icon: "bt", name: "Bluetooth", on: r.bt.on, flip: () => r.cc.helper("bt-set " + (r.bt.on ? "off" : "on"), r.later),
          menu: () => [{ sec: "Bluetooth" }, { label: r.tt("Activer le Bluetooth", "Enable Bluetooth"), checked: r.bt.on, action: () => r.cc.helper("bt-set " + (r.bt.on ? "off" : "on"), r.later) }, { sep: true }]
                .concat(r.bt.devices.map(d => ({ label: d.name, icon: /mouse/.test(d.icon) ? "mouse" : /keyboard/.test(d.icon) ? "kbd" : /audio|head/.test(d.icon) ? "headphones" : "bt", right: d.connected ? r.tt("Connecté", "Connected") : r.tt("Appairé", "Paired"), action: () => r.cc.helper((d.connected ? "bt-disconnect " : "bt-connect ") + d.mac, r.later) })))
                .concat([{ sep: true }, { label: r.tt("Appairer un appareil…", "Pair a device…"), icon: "plus", action: () => r.cc.open("bluedevil-wizard") }, { label: r.tt("Configurer le Bluetooth…", "Configure Bluetooth…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_bluetooth") }]) },
        { k: "night", icon: "sunset", name: r.tt("Lumière douce", "Night light"), on: r.night, flip: () => r.cc.helper("night-set " + (r.night ? "off" : "on"), r.later),
          menu: () => [{ sec: r.tt("Lumière douce", "Night light") }, { label: r.tt("Activer", "Enable"), checked: r.night, action: () => r.cc.helper("night-set " + (r.night ? "off" : "on"), r.later) }, { sep: true }, { label: r.tt("Configurer la lumière douce…", "Configure night light…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_nightlight") }] },
        { k: "dnd", icon: "belloff", name: r.tt("Ne pas déranger", "Do not disturb"), on: r.dnd, flip: () => r.cc.helper("dnd-set " + (r.dnd ? "off" : "on"), r.later),
          menu: () => [{ sec: r.tt("Ne pas déranger", "Do not disturb") }, { label: r.tt("Activer", "Enable"), checked: r.dnd, action: () => r.cc.helper("dnd-set " + (r.dnd ? "off" : "on"), r.later) },
                       { label: r.tt("Pendant 1 heure", "For 1 hour"), icon: "timer", action: () => r.cc.helper("dnd-set on 60", r.later) }, { label: r.tt("Pendant 4 heures", "For 4 hours"), icon: "moon", action: () => r.cc.helper("dnd-set on 240", r.later) },
                       { sep: true }, { label: r.tt("Configurer les notifications…", "Configure notifications…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_notifications") }] },
        { k: "mic", icon: "mic", name: r.tt("Micro", "Microphone"), on: !r.micMuted, flip: () => { r.micMuted = !r.micMuted; r.cc.sh("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") },
          menu: () => [{ sec: r.tt("Micro", "Microphone") }, { label: r.micMuted ? r.tt("Réactiver le micro", "Unmute mic") : r.tt("Couper le micro", "Mute mic"), icon: "mic", action: () => { r.micMuted = !r.micMuted; r.cc.sh("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") } }, { sep: true }, { label: r.tt("Configurer le son…", "Configure audio…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_pulseaudio") }] },
        { k: "vpn", icon: "shield", name: "VPN", on: r.vpnOn, flip: () => { if (r.vpns.length) r.cc.helper("vpn-set " + r.cc.q(r.vpns[0].name) + (r.vpnOn ? " off" : " on"), r.later); else r.cc.open("systemsettings kcm_networkmanagement") },
          menu: () => [{ sec: "VPN" }].concat(r.vpns.map(v => ({ label: v.name, icon: "shield", checked: v.active, right: v.active ? r.tt("Connecté", "Connected") : "", action: () => r.cc.helper("vpn-set " + r.cc.q(v.name) + (v.active ? " off" : " on"), r.later) })))
                .concat([{ sep: true }, { label: r.tt("Configurer les VPN…", "Configure VPNs…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_networkmanagement") }]) },
        { k: "sleep", icon: "timer", name: r.tt("Veille auto", "Auto sleep"), on: !r.noSleep, flip: () => r.cc.helper("nosleep " + (r.noSleep ? "off" : "on"), r.later),
          menu: () => [{ sec: r.tt("Veille", "Sleep") }, { label: r.tt("Veille automatique", "Auto sleep"), checked: !r.noSleep, action: () => r.cc.helper("nosleep " + (r.noSleep ? "off" : "on"), r.later) }, { sep: true }, { label: r.tt("Configurer l'énergie…", "Configure power…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_powerdevilprofilesconfig") }] },
        { k: "phone", icon: "phone", name: r.tt("Téléphone", "Phone"), on: !!r.phone.connected, flip: () => r.cc.openApp("org.kde.kdeconnect.app", "kdeconnect-app"),
          menu: () => [{ sec: "KDE Connect" }, { label: r.phone.name || r.tt("Aucun téléphone", "No phone"), icon: "phone", right: r.phone.battery != null ? r.phone.battery + " %" : "" }, { label: r.tt("Faire sonner", "Ring it"), icon: "bell", action: () => r.cc.helper("phone-ring", null) },
                       { label: r.tt("Envoyer un fichier…", "Send a file…"), icon: "up", action: () => r.cc.open("kdeconnect-handler --open") }, { sep: true }, { label: r.tt("Configurer KDE Connect…", "Configure KDE Connect…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_kdeconnect") }] }
    ]
    // ce que dit chaque carte sous son nom
    function sub(it) {
        const T = r.tt, on = it.on
        if (it.k === "wifi") { const a = r.wifi.networks.find(n => n.active); return !on ? (r.wifi.wired ? T("Câble branché", "Wired") : T("Coupé", "Off")) : a ? a.ssid : T("Non connecté", "Not connected") }
        if (it.k === "bt") { const a = r.bt.devices.filter(d => d.connected); return !on ? T("Coupé", "Off") : a.length ? a[0].name + (a.length > 1 ? " +" + (a.length - 1) : "") : T("Rien de connecté", "Nothing connected") }
        if (it.k === "dnd") return on ? T("Silence total", "Total silence") : T("Désactivé", "Off")
        if (it.k === "mic") return on ? T("Ouvert", "Open") : T("Coupé", "Muted")
        if (it.k === "vpn") { const a = r.vpns.find(v => v.active); return a ? a.name : T("Déconnecté", "Disconnected") }
        if (it.k === "phone") return on ? (r.phone.name || T("Connecté", "Connected")) : T("Absent", "Away")
        return on ? T("Activée", "On") : T("Coupée", "Off")
    }
    columns: Math.max(1, Math.round((r.tile ? r.tile.cw : 5) / 2.6))
    readonly property int rowsN: Math.max(1, Math.min(Math.ceil(items.length / columns), Math.round((r.tile ? r.tile.ch : 5) / 1.65)))
    spacing: 9
    Repeater {
        model: r.items.slice(0, r.columns * r.rowsN)
        delegate: CardButton {
            required property var modelData
            cc: r.cc
            width: (r.width - (r.columns - 1) * 9) / r.columns
            height: (r.height - (r.rowsN - 1) * 9) / r.rowsN
            icon: modelData.icon; text: modelData.name; sub: r.sub(modelData)
            on: !!modelData.on
            tipSub: modelData.k === "phone" ? r.tt("Clique pour ouvrir KDE Connect", "Click to open KDE Connect") : (on ? r.tt("Clique pour couper", "Click to turn off") : r.tt("Clique pour activer", "Click to turn on")) + r.tt(". Clic droit : options", ". Right-click: options")
            menu: modelData.menu
            onClicked: modelData.flip()
        }
    }
}
