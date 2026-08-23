import QtQuick 2.12
import theme 1.0

Item {
    id: blecard

    width: 270
    height: 200

    // =========================================================
    // DATA / PROPERTIES
    // =========================================================

    // Device information
    property string deviceName: "TPMS Sensor West"
    property string deviceType: "ECU Diagnostics Hub"

    // Signal
    // Strong / Medium / Weak
    property string signalStrength: "Strong"

    // Connection status
    // true  = Connected & Active
    // false = Not connect
    property bool connected: true

    // Button
    property string buttonText: "Select Device"


    // =========================================================
    // SIGNAL COLORS
    // =========================================================

    readonly property color signalColor:
        signalStrength === "Strong"
            ? "#10B981"
            : signalStrength === "Medium"
                ? "#F59E0B"
                : "#EF4444"


    // =========================================================
    // CONNECTION COLORS
    // =========================================================

    readonly property color statusColor:
        connected ? "#10B981" : "#FF0004"


    // =========================================================
    // CARD
    // =========================================================

    Rectangle {
        id: cardBackground

        anchors.fill: parent

        radius: 24

        color: Theme.card_status_background

        border.width: 1
        border.color: Theme.card_status_stroke
    }


    // =========================================================
    // CARD CONTENT
    // =========================================================

    Item {
        id: cardContent

        width: 222
        height: parent.height

        anchors.horizontalCenter: parent.horizontalCenter


        // =====================================================
        // HEADER
        // =====================================================

        Item {
            id: cardheader

            width: 222
            height: 48

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 10


            // =================================================
            // BLUETOOTH ICON
            // =================================================

            Item {
                id: iconble

                width: 48
                height: 48

                anchors.left: parent.left


                Rectangle {
                    anchors.fill: parent

                    radius: width / 2

                    color: Theme.color_ble_rec

                    border.width: 1
                    border.color: Theme.color_ble_stroke
                }


                Image {
                    id: img

                    source: "../assets/images/bluetooth_icon/Vector.svg"

                    width: 24
                    height: 24

                    fillMode: Image.PreserveAspectFit

                    anchors.centerIn: parent
                }
            }


            // =================================================
            // SIGNAL
            // =================================================

            Item {
                id: signal

                width: 77
                height: 27

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter


                // Signal background
                Rectangle {
                    anchors.fill: parent

                    radius: 20

                    color: blecard.signalColor

                    opacity: 0.1333
                }


                // Signal dot
                Rectangle {
                    width: 8
                    height: 8

                    radius: 4

                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 12

                    color: blecard.signalColor
                }


                // Signal text
                Text {
                    id: textpower

                    text: blecard.signalStrength

                    width: 39
                    height: 15

                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 13

                    font.pixelSize: 12

                    color: blecard.signalColor

                    verticalAlignment: Text.AlignVCenter
                }
            }
        }


        // =====================================================
        // DEVICE NAME
        // =====================================================

        Text {
            id: nameble

            text: blecard.deviceName

            width: 222
            height: 17

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 67

            font.pixelSize: 14

            color: Theme.text_color

            verticalAlignment: Text.AlignVCenter

            elide: Text.ElideRight
        }


        // =====================================================
        // DEVICE TYPE
        // =====================================================

        Text {
            id: deviceTypeText

            text: blecard.deviceType

            width: 222
            height: 16

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: nameble.bottom
            anchors.topMargin: 6

            font.pixelSize: 10

            color: "#8A8795"

            verticalAlignment: Text.AlignVCenter

            elide: Text.ElideRight
        }


        // =====================================================
        // FOOTER
        // =====================================================

        Item {
            id: footer

            width: 159
            height: 72

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 112


            // =================================================
            // CONNECTION STATUS
            // =================================================

            Item {
                id: statuscheck

                width: parent.width
                height: 16

                anchors.top: parent.top
                anchors.topMargin: 8


                // =============================================
                // STATUS ICON
                // =============================================

                Image {
                    id: iconcheck

                    width: 16
                    height: 16

                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter

                    source: blecard.connected
                            ? "../assets/images/bluetooth_icon/check-success.svg"
                            : "../assets/images/bluetooth_icon/check-wrong.svg"

                    fillMode: Image.PreserveAspectFit
                }


                // =============================================
                // STATUS TEXT
                // =============================================

                Text {
                    id: textstatus

                    text: blecard.connected
                          ? qsTr("Connected & Active")
                          : qsTr("Not connect")

                    width: 125
                    height: 16

                    anchors.right: parent.right
                    anchors.rightMargin: 10

                    font.pixelSize: 13

                    color: blecard.statusColor

                    verticalAlignment: Text.AlignVCenter

                    elide: Text.ElideRight
                }
            }


            // =================================================
            // SELECT BUTTON
            // =================================================

            Item {
                id: button

                width: parent.width
                height: 40

                anchors.bottom: parent.bottom


                Rectangle {
                    anchors.fill: parent

                    color: "#2F80ED"

                    radius: 14
                }


                Text {
                    id: textbutton

                    text: blecard.buttonText

                    width: 81
                    height: 15

                    anchors.centerIn: parent

                    font.pixelSize: 12

                    color: "#FFF"

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
