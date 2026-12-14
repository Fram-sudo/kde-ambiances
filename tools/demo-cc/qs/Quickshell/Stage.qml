pragma Singleton
import QtQuick
QtObject {
  property Item root: null
  property int zc: 0
  readonly property var screen: ({ name: "DP-1", width: 1920, height: 1080, x: 0, y: 0 })
  property var env: ({ HOME: "/home/demo", USER: "demo", LANG: "fr_FR.UTF-8", XDG_RUNTIME_DIR: "@BUILD@/run" })
  property var files: ({})
  property var replies: []
  function reply(cmd) { for (const r of replies) if (new RegExp(r[0]).test(cmd)) return typeof r[1] === "function" ? r[1](cmd) : r[1]; return "" }
  function nextZ() { zc++; return zc }
}
