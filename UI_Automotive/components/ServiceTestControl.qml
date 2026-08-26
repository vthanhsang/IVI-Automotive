import QtQuick 2.12

Item {
    id: root

    width: 500
    height: 56

    // ── Public properties ──────────────────────────────
    property string title: "Fan"
    property bool active: false

    // ── Card ───────────────────────────────────────────
    Rectangle {
        anchors.fill: parent

        radius: 12
        border.width: 1
        border.color: "#2A2636"
        color: "#14111B"
    }

    // ── Text area ──────────────────────────────────────
    Item {
        id: textArea

        width: 150
        height: 32

        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter

        Text {
            id: titleText

            text: root.title

            font.pixelSize: 14
            font.bold: true

            color: "#FFFFFF"

            anchors.left: parent.left
            anchors.top: parent.top
        }

        Text {
            id: statusText

            text: root.active ? "Status: ON" : "Status: OFF"

            font.pixelSize: 11
            color: "#FFFFFF"

            anchors.left: parent.left
            anchors.bottom: parent.bottom
        }
    }

    // ── Toggle ─────────────────────────────────────────
    Item {
        id: toggle

        width: 97
        height: 31

        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter

        // Toggle outer border
        Rectangle {
            anchors.fill: parent

            radius: 8

            color: "#1C1924"

            border.width: 1
            border.color: "#FFFFFF"
        }

        // ── ON ─────────────────────────────────────────
        Rectangle {
            id: toggleOn

            width: 43
            height: 25

            anchors.left: parent.left
            anchors.leftMargin: 3
            anchors.verticalCenter: parent.verticalCenter

            radius: 6

            color: root.active
                   ? "#10B981"
                   : "#1C1924"

            Text {
                anchors.centerIn: parent

                text: "ON"

                font.pixelSize: 12
                font.bold: true

                color: root.active
                       ? "#FFFFFF"
                       : "#8A8795"
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    root.active = true
                }
            }
        }

        // ── OFF ────────────────────────────────────────
        Rectangle {
            id: toggleOff

            width: 43
            height: 25

            anchors.right: parent.right
            anchors.rightMargin: 3
            anchors.verticalCenter: parent.verticalCenter

            radius: 6

            color: !root.active
                   ? "#EF4444"
                   : "#1C1924"

            Text {
                anchors.centerIn: parent

                text: "OFF"

                font.pixelSize: 12
                font.bold: true

                color: !root.active
                       ? "#FFFFFF"
                       : "#8A8795"
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    root.active = false
                }
            }
        }
    }
}
