import QtQuick
import QtQuick.Effects
Item {
  id: r
  property color color: "white"; property real radius: 0
  property QtObject border: QtObject { property int width: 0; property color color: "transparent" }
  default property alias kids: inner.data
  Item { id: inner; anchors.fill: parent; layer.enabled: true; visible: false; clip: true; Rectangle { anchors.fill: parent; color: r.color; z: -1 } }
  Item { id: m; anchors.fill: parent; layer.enabled: true; visible: false; Rectangle { anchors.fill: parent; radius: r.radius } }
  MultiEffect { anchors.fill: parent; source: inner; maskEnabled: true; maskSource: m; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
}
