pragma Singleton
import QtQuick
QtObject {
  property var list: []
  readonly property QtObject applications: QtObject { readonly property var values: list }
  function byId(id) { id = String(id || "").toLowerCase().replace(/\.desktop$/, ""); return list.find(e => e.id.toLowerCase() === id) || null }
  function heuristicLookup(id) { id = String(id || "").toLowerCase(); return list.find(e => e.id.toLowerCase().indexOf(id) >= 0 || e.name.toLowerCase() === id) || null }
}
