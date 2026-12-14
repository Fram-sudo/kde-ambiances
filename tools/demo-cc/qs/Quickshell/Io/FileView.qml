import QtQuick
import Quickshell
QtObject {
  id: f
  property string path
  property bool watchChanges
  property bool printErrors
  property bool blockLoading
  property bool atomicWrites
  property QtObject adapter: null
  default property list<QtObject> data
  signal loaded()
  signal loadFailed(int error)
  signal fileChanged()
  signal adapterUpdated()
  function text() { return Stage.files[path] || "" }
  function reload() { Qt.callLater(load) }
  function writeAdapter() {}
  function setText(t) { const o = Stage.files; o[path] = t; Stage.files = o }
  function load() {
    const ad = adapter || data.find(x => x && x.__isAdapter)
    if (Stage.files[path] === undefined) { loadFailed(2); return }
    if (ad) { try { const j = JSON.parse(Stage.files[path]); for (const k in j) if (k in ad) ad[k] = j[k] } catch (e) {} }
    loaded()
  }
  Component.onCompleted: Qt.callLater(load)
}
