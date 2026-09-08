// components/KeyButton.qml
// Qt 6.8.2

import QtQuick
import QtQuick.Controls

Rectangle {
    id: keyBtn

    property string label:  ""
    property bool   accent: false
    property bool   dark:   false

    signal tapped()

    height: 52
    radius: 10

    color: {
        if (ma.pressed) {
            if (accent) return "#1a5bb8"
            if (dark)   return "#0a0d16"
            return "#2a3148"
        }
        if (accent) return "#2F80ED"
        if (dark)   return "#0f1220"
        return "#141928"
    }

    border.color: accent ? "#2F80ED55" : "#1e2535"
    border.width: 1

    Behavior on color { ColorAnimation { duration: 60 } }

    Text {
        anchors.centerIn: parent
        text:  keyBtn.label
        color: keyBtn.accent ? "#ffffff" : "#c8d0de"
        font.pixelSize: {
            if (keyBtn.label.length > 3) return 12
            if (keyBtn.label.length > 1) return 14
            return 22
        }
        font.bold: keyBtn.dark || keyBtn.accent
    }

    // MouseArea thay vì TapHandler — consume event, KHÔNG bubble lên backdrop
    MouseArea {
        id: ma
        anchors.fill: parent
        // acceptedButtons mặc định = Qt.LeftButton
        // propagateComposedEvents = false (mặc định) → block backdrop
        onClicked: keyBtn.tapped()
    }
}
