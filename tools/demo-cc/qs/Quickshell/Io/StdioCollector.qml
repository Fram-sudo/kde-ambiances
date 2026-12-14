import QtQuick
QtObject { property string text: ""; signal streamFinished(); function feed(t) { text = t; streamFinished() } }
