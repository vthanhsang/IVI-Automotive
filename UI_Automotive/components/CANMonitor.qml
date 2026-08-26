import QtQuick 2.12

Item {
    id: root

    width: 484
    height: 330

    // ── Public properties ──────────────────────────────
    property bool live: true

    // ── Background ─────────────────────────────────────
    Rectangle {
        anchors.fill: parent

        radius: 12

        color: "#14111B"

        border.width: 1
        border.color: "#2A2636"
    }

    // ── Header ─────────────────────────────────────────
    Item {
        id: header

        width: parent.width
        height: 36

        anchors.top: parent.top

        Rectangle{
            anchors.fill: parent
            color: "#0B090E"

        }

        Text {
            id: title

            text: qsTr("CAN MONITOR")

            color: "#FFFFFF"

            font.pixelSize: 11
            font.bold: true

            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
        }

        // ── LIVE badge ─────────────────────────────────
        Item {
            id: liveBadge

            width: 52
            height: 20

            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                anchors.fill: parent

                radius: 6

                color: "#10B981"
                opacity: 0.18
            }

            Rectangle {
                width: 6
                height: 6

                radius: 3

                color: "#10B981"

                anchors.left: parent.left
                anchors.leftMargin: 9
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: root.live ? "LIVE" : "OFF"

                color: root.live
                       ? "#10B981"
                       : "#8A8795"

                font.pixelSize: 9
                font.bold: true

                anchors.left: parent.left
                anchors.leftMargin: 19
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // ── Table header ───────────────────────────────────
    Item {
        id: tableHeader

        width: parent.width - 2
        height: 28

        anchors.left: parent.left
        anchors.leftMargin: 1

        anchors.top: header.bottom

        Rectangle {
               anchors.fill: parent

               color: "#1C1924"
               radius: 12
           }

           // Che 2 góc dưới
           Rectangle {
               width: parent.width
               height: 12

               anchors.bottom: parent.bottom

               color: "#1C1924"
           }

        Text {
            text: "ID"

            width: 60
            color: "#1EFF00"

            font.pixelSize: 9
            font.bold: true

            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: "DLC"

            width: 40

            color: "#1EFF00"

            font.pixelSize: 9
            font.bold: true

            anchors.left: parent.left
            anchors.leftMargin: 70
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: "DATA"

            color: "#1EFF00"

            font.pixelSize: 9
            font.bold: true

            anchors.left: parent.left
            anchors.leftMargin: 106
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: "TIME"

            color: "#1EFF00"

            font.pixelSize: 9
            font.bold: true

            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // ── CAN frame list ─────────────────────────────────
    ListView {
        id: canList

        anchors.left: parent.left
        anchors.right: parent.right

        anchors.top: tableHeader.bottom
        anchors.bottom: parent.bottom

        clip: true

        boundsBehavior: Flickable.StopAtBounds

        model: ListModel {

            ListElement {
                canId: "0x101"
                dlc: "8"
                data: "81 A6 3B 5E 1E F0 CF 3D"
                timestamp: "25:00.643"
            }

            ListElement {
                canId: "0x300"
                dlc: "2"
                data: "01 F6"
                timestamp: "25:00.284"
            }

            ListElement {
                canId: "0x401"
                dlc: "6"
                data: "50 FC 3D 77 F8 FA"
                timestamp: "24:59.803"
            }

            ListElement {
                canId: "0x200"
                dlc: "4"
                data: "2D 64 D8 24"
                timestamp: "24:59.401"
            }

            ListElement {
                canId: "0x300"
                dlc: "2"
                data: "64 0A"
                timestamp: "24:59.002"
            }

            ListElement {
                canId: "0x201"
                dlc: "8"
                data: "AA 4B 2E EE B1 69 A3 20"
                timestamp: "24:58.602"
            }

            ListElement {
                canId: "0x101"
                dlc: "8"
                data: "C7 CE 31 8C 97 6C CC 17"
                timestamp: "24:58.200"
            }

            ListElement {
                canId: "0x100"
                dlc: "8"
                data: "36 D3 D7 94 9B 17 53 F1"
                timestamp: "24:57.802"
            }
            ListElement {
                canId: "0x300"
                dlc: "2"
                data: "64 0A"
                timestamp: "24:59.002"
            }

            ListElement {
                canId: "0x201"
                dlc: "8"
                data: "AA 4B 2E EE B1 69 A3 20"
                timestamp: "24:58.602"
            }

            ListElement {
                canId: "0x101"
                dlc: "8"
                data: "C7 CE 31 8C 97 6C CC 17"
                timestamp: "24:58.200"
            }

            ListElement {
                canId: "0x100"
                dlc: "8"
                data: "36 D3 D7 94 9B 17 53 F1"
                timestamp: "24:57.802"
            }
        }

        delegate: Item {
            id: frameRow

            width: canList.width
            height: 26

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom

                height: 1

                color: "#2A2636"
                opacity: 0.7
            }

            // ID
            Text {
                text: model.canId

                color: "#1683FF"

                font.pixelSize: 10
                font.bold: true

                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
            }

            // DLC
            Text {
                text: model.dlc

                color: "#8A8795"

                font.pixelSize: 10

                anchors.left: parent.left
                anchors.leftMargin: 70
                anchors.verticalCenter: parent.verticalCenter
            }

            // DATA
            Text {
                text: model.data

                color: "#D7D4DF"

                font.pixelSize: 10

                anchors.left: parent.left
                anchors.leftMargin: 106
                anchors.verticalCenter: parent.verticalCenter
            }

            // TIME
            Text {
                text: model.timestamp

                color: "#8A8795"

                font.pixelSize: 10

                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
