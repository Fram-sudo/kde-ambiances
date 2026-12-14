import QtQuick
QtObject { property string splitMarker: "\n"; signal read(string data); function feed(t) { for (const l of String(t).split("\n")) if (l !== "") read(l) } }
