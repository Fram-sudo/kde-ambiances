import QtQuick
QtObject {
  property string sensorId
  property int updateRateLimit
  readonly property var base: ({ "gpu/gpu1/totalVram": 512 * 1048576, "gpu/gpu2/totalVram": 16 * 1073741824, "cpu/all/usage": 9, "cpu/all/averageFrequency": 4650,
     "cpu/all/averageTemperature": 47, "gpu/gpu2/usage": 6, "gpu/gpu2/temperature": 42, "gpu/gpu2/power": 18, "gpu/gpu2/coreFrequency": 512,
     "gpu/gpu2/usedVram": 2.1 * 1073741824, "memory/physical/used": 9.6 * 1073741824, "memory/physical/total": 30.5 * 1073741824,
     "network/all/download": 320 * 1024, "network/all/upload": 42 * 1024, "disk/all/read": 1.2 * 1048576, "disk/all/write": 380 * 1024 })
  property real value: base[sensorId] || 0
}
