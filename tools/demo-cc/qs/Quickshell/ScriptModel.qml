import QtQuick
ListModel { id: m
  property var values: []; property string objectProp: ""
  onValuesChanged: { const v = values.map(String); for (let i = count - 1; i >= 0; i--) if (v.indexOf(get(i).modelData) < 0) remove(i); v.forEach((k, i) => { let f = -1; for (let j = 0; j < count; j++) if (get(j).modelData === k) f = j; if (f < 0) append({ modelData: k }) }) }
}
