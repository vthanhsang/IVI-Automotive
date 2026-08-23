import QtQuick 2.12
import theme 1.0
import QtGraphicalEffects 1.12
import "../components"

Item{
    id: blepage
    anchors.fill: parent

    Rectangle{
        anchors.fill: parent
        color: Theme.background
    }
    //header

    Item {
        id: header
        width: 342
        height: 123
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 12


        //icon
        Item {
            id: iconble

            width: 56
            height: 56

            anchors.horizontalCenter: parent.horizontalCenter

            // Shadow
            DropShadow {
                anchors.fill: circle
                source: circle

                color: "white"
                radius: 14
                samples: 17
                horizontalOffset: 0
                verticalOffset: 0
                opacity: 0.9
            }

            // Circle
            Rectangle {
                id: circle

                anchors.fill: parent

                color: "#22207FFF"

                border.width: 2
                border.color: "#2F80ED"

                radius: width / 2
            }

            Image {
                id: imgble

                source: "../assets/images/bluetooth_icon/bluetooth.svg"

                width: 36
                height: 36

                fillMode: Image.PreserveAspectFit
                anchors.centerIn: parent
            }
        }

        //text
        Item {
            id: textt
            width: parent.width
            height: 55
            anchors.bottom: parent.bottom


            Text {
                id: title
                width: parent.width
                height: 34
                text: qsTr("Sensor Monitoring System")
                font.pixelSize: 24
                color: Theme.text_color
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                id: subt
                text: qsTr("Select a device to monitor live diagnostics and status")
                width: parent.width
                height: 15
                font.pixelSize: 12
                color: "#8A8795"
                anchors.bottom: parent.bottom
                horizontalAlignment: Text.AlignHCenter
            }

        }

    }

    //list
    Item {
        id: listble

        width: 858
        height: 424

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 148


        // =========================================================
        // BLUETOOTH DEVICES DATA
        // =========================================================

        ListModel {
            id: bluetoothDevices

            ListElement {
                deviceName: "TPMS Sensor West"
                deviceType: "ECU Diagnostics Hub"
                signalStrength: "Strong"
                connected: true
            }

            ListElement {
                deviceName: "OBD-II Smart Interface"
                deviceType: "ECU Diagnostics Hub"
                signalStrength: "Medium"
                connected: true
            }

            ListElement {
                deviceName: "ThermaLink Engine Probe"
                deviceType: "Core Temp Monitor"
                signalStrength: "Strong"
                connected: false
            }

            ListElement {
                deviceName: "TPMS Sensor West"
                deviceType: "ECU Diagnostics Hub"
                signalStrength: "Strong"
                connected: true
            }

            ListElement {
                deviceName: "ThermaLink Engine Probe"
                deviceType: "Core Temp Monitor"
                signalStrength: "Strong"
                connected: false
            }

            ListElement {
                deviceName: "ThermaLink Engine Probe"
                deviceType: "Core Temp Monitor"
                signalStrength: "Strong"
                connected: false
            }

            // Test thêm device để kiểm tra scroll
            ListElement {
                deviceName: "Engine Temperature Sensor"
                deviceType: "Core Temp Monitor"
                signalStrength: "Strong"
                connected: true
            }

            ListElement {
                deviceName: "Battery Monitor"
                deviceType: "Vehicle Diagnostics"
                signalStrength: "Medium"
                connected: true
            }

            ListElement {
                deviceName: "Wheel Speed Sensor"
                deviceType: "ABS Diagnostics"
                signalStrength: "Weak"
                connected: false
            }

            ListElement {
                deviceName: "Brake Pressure Sensor"
                deviceType: "Brake System"
                signalStrength: "Strong"
                connected: true
            }

            ListElement {
                deviceName: "Coolant Temperature"
                deviceType: "Engine Diagnostics"
                signalStrength: "Medium"
                connected: true
            }

            ListElement {
                deviceName: "Fuel Pressure Sensor"
                deviceType: "Engine Diagnostics"
                signalStrength: "Weak"
                connected: false
            }
        }


        // =========================================================
        // SCROLL AREA
        // =========================================================

        Flickable {
            id: flickable

            anchors.fill: parent

            clip: true

            // Không cho scroll ngang
            contentWidth: width

            // Chiều cao sẽ theo Grid
            contentHeight: bleGrid.height

            boundsBehavior: Flickable.StopAtBounds


            // =====================================================
            // GRID
            // =====================================================

            Grid {
                id: bleGrid

                width: 858

                columns: 3

                // QUAN TRỌNG:
                // mỗi card cách nhau đúng 24px
                columnSpacing: 24
                rowSpacing: 24


                // =================================================
                // BLUETOOTH CARD COMPONENT
                // =================================================

                Repeater {
                    model: bluetoothDevices

                    BluetoothCard {
                        deviceName: model.deviceName
                        deviceType: model.deviceType
                        signalStrength: model.signalStrength
                        connected: model.connected
                    }
                }
            }
        }
    }


}
