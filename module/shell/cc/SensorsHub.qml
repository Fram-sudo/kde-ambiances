// Mesures système via les capteurs de KDE (ksystemstats) : marche avec AMD, NVIDIA et Intel.
// Garde 60 secondes d'historique pour les graphiques.
import QtQuick
import org.kde.ksysguard.sensors as Sensors

Item {
    id: h
    readonly property string gpu: (g2v.value || 0) > (g1v.value || 0) ? "gpu2" : "gpu1"   // la carte avec le plus de VRAM
    Sensors.Sensor { id: g1v; sensorId: "gpu/gpu1/totalVram" }
    Sensors.Sensor { id: g2v; sensorId: "gpu/gpu2/totalVram" }
    Sensors.Sensor { id: cpuU; sensorId: "cpu/all/usage"; updateRateLimit: 1000 }
    Sensors.Sensor { id: cpuF; sensorId: "cpu/all/averageFrequency"; updateRateLimit: 1000 }
    Sensors.Sensor { id: cpuT; sensorId: "cpu/all/averageTemperature"; updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuU; sensorId: "gpu/" + h.gpu + "/usage"; updateRateLimit: 1000 }
    Sensors.Sensor { id: gpuT; sensorId: "gpu/" + h.gpu + "/temperature"; updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuP; sensorId: "gpu/" + h.gpu + "/power"; updateRateLimit: 1000 }
    Sensors.Sensor { id: gpuF; sensorId: "gpu/" + h.gpu + "/coreFrequency"; updateRateLimit: 1000 }
    Sensors.Sensor { id: vramU; sensorId: "gpu/" + h.gpu + "/usedVram"; updateRateLimit: 2000 }
    Sensors.Sensor { id: vramT; sensorId: "gpu/" + h.gpu + "/totalVram" }
    Sensors.Sensor { id: ramU; sensorId: "memory/physical/used"; updateRateLimit: 2000 }
    Sensors.Sensor { id: ramT; sensorId: "memory/physical/total" }
    Sensors.Sensor { id: netD; sensorId: "network/all/download"; updateRateLimit: 1000 }
    Sensors.Sensor { id: netU; sensorId: "network/all/upload"; updateRateLimit: 1000 }
    Sensors.Sensor { id: dR; sensorId: "disk/all/read"; updateRateLimit: 1000 }
    Sensors.Sensor { id: dW; sensorId: "disk/all/write"; updateRateLimit: 1000 }

    readonly property real cpu: cpuU.value || 0
    readonly property real cpuGHz: (cpuF.value || 0) / 1000
    readonly property real cpuTemp: cpuT.value || 0
    readonly property real gpuLoad: gpuU.value || 0
    readonly property real gpuTemp: gpuT.value || 0
    readonly property real gpuW: gpuP.value || 0
    readonly property real gpuMHz: gpuF.value || 0
    readonly property real vramUsed: vramU.value || 0
    readonly property real vramTotal: vramT.value || 0
    readonly property real ramUsed: ramU.value || 0
    readonly property real ramTotal: ramT.value || 0
    readonly property real down: netD.value || 0
    readonly property real up: netU.value || 0
    readonly property real diskRead: dR.value || 0
    readonly property real diskWrite: dW.value || 0

    property var cpuH: []
    property var gpuH: []
    property var netH: []
    Timer {
        interval: 1000; repeat: true; running: true
        onTriggered: {
            h.cpuH = h.cpuH.concat([h.cpu]).slice(-60)
            h.gpuH = h.gpuH.concat([h.gpuLoad]).slice(-60)
            h.netH = h.netH.concat([h.down]).slice(-60)
        }
    }
}
