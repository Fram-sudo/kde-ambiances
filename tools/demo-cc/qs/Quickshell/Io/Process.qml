import QtQuick
import Quickshell
QtObject {
  id: p
  property var command: []
  property bool running: false
  property bool stdinEnabled: false
  property var environment
  property string workingDirectory
  property QtObject stdout: null
  property QtObject stderr: null
  property int processId: 0
  signal exited(int exitCode, int exitStatus)
  signal started()
  readonly property string cmd: (command || []).join(" ")
  readonly property bool daemon: /helper serve/.test(cmd)
  onRunningChanged: if (running && !daemon) Qt.callLater(go)
  function go() { if (!running) return; const out = Stage.reply(p.cmd); if (stdout && stdout.feed) stdout.feed(out); running = false; exited(0, 0) }
  function write(s) {
    for (const line of String(s).split("\n")) {
      const i = line.indexOf("\t"); if (i < 0) continue
      const n = line.slice(0, i), c = line.slice(i + 1)
      const o = Stage.reply("ambiance-helper " + c)
      Qt.callLater(() => { if (stdout && stdout.feed) stdout.feed(n + "\t" + JSON.stringify(o)) })
    }
  }
}
