import QtQuick 2.12

Item {
    id: root

    width: 238
    height: 81

    // ── Public properties ──────────────────────────────
    property string title: "TEMPERATURE"
    property string value: "28.5"
    property string unitText: "°C · Coolant"

    property color valueColor: "#FFFFFF"
    property color accentColor: "#FFFFFF"

    // ── Background ─────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        color: "#14111B"
    }

    // ── Left accent line ───────────────────────────────
    Rectangle {
        width: 2
        height: parent.height

        color: root.accentColor
        opacity: 0.4

        anchors.left: parent.left
    }

    // ── Title ───────────────────────────────────────────
    Text {
        id: titleText

        text: root.title

        font.pixelSize: 10
        font.bold: true

        color: "#FFFFFF"

        anchors.left: parent.left
        anchors.top: parent.top

        anchors.leftMargin: 14
        anchors.topMargin: 8
    }

    // ── Value ───────────────────────────────────────────
    Text {
        id: valueText

        text: root.value

        font.pixelSize: 28
        font.bold: true

        color: root.valueColor

        anchors.left: parent.left
        anchors.top: parent.top

        anchors.leftMargin: 14
        anchors.topMargin: 24
    }

    // ── Unit ────────────────────────────────────────────
    Text {
        id: unitTextItem

        text: root.unitText

        font.pixelSize: 11

        color: "#FFFFFF"

        anchors.left: parent.left
        anchors.top: parent.top

        anchors.leftMargin: 14
        anchors.topMargin: 60
    }
}
