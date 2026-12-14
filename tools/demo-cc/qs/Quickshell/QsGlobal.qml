pragma Singleton
import QtQuick
QtObject {
  readonly property var screens: [Stage.screen]
  function env(n) { return Stage.env[n] !== undefined ? Stage.env[n] : "" }
  function execDetached(a) {}
  function iconPath(n, fb) { return n ? "image://icon/" + n : (typeof fb === "string" ? "image://icon/" + fb : "") }
  readonly property string shellDir: "@BUILD@/shell"
}
