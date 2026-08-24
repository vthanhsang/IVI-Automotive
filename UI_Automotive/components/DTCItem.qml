import QtQuick 2.12

Item {
    id: root

    width: 984
    height: 39

    property string code: "0x123456"
    property string description: "Fan motor - overcurrent detected"
    property string status: "Active"
    property color statusColor: "#EF4444"

    // Background
    Rectangle {
        anchors.fill: parent

        color: "#000000"
        border.width: 1
        border.color: "#2A2636"
    }

    // ── CODE ────────────────────────────────────────────
    Text {
        id: idcode

        width: 120
        height: 15

        text: root.code

        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter

        color: "#FFFFFF"
        font.pixelSize: 13
    }

    // ── DESCRIPTION ────────────────────────────────────
    Text {
        id: descrip

        width: 752
        height: 15

        text: root.description

        anchors.left: idcode.right
        anchors.verticalCenter: parent.verticalCenter

        color: "#FFFFFF"
        font.pixelSize: 13
    }

    // ── STATUS ─────────────────────────────────────────
    Item {
        id: st

        width: 80
        height: 19

        anchors.left: descrip.right
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            anchors.fill: parent

            color: root.statusColor
            opacity: 0.2
            radius: 5
        }

        Text {
            text: root.status

            anchors.centerIn: parent

            font.pixelSize: 11
            font.bold: true

            color: root.statusColor
        }
    }
}
