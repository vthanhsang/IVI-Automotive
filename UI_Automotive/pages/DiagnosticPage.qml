import QtQuick 2.12
import theme 1.0
import "../components"
Item{
        id: root

     signal backRequested
     signal serviceTestRequested

    width: 1024
    height: 600

    Rectangle{
        anchors.fill: parent
        color: Theme.background
    }


    //header
    Item {
        id: header
        width: 984
        height: 33
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 16


        //leftarea
        Item {
            id: leftarea
            width: 240
            height: parent.height

            Item {
                id: buttonback
                width: 82
                height: 33

                Rectangle{
                    radius: 8
                    color: "#1C1924"
                    anchors.fill: parent
                }

                Image{
                    id: imgback
                    source: "../assets/images/diagnostic_icon/back_icon.svg"
                    fillMode: Image.PreserveAspectFit
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    width: 12
                    height: 12

                }
                Text {
                    id: textback
                    text: qsTr("Back")
                    width: 40
                    height: 17
                    anchors.left: imgback.right
                    anchors.leftMargin: 8
                    font.pixelSize: 14
                    color: "#FFF"
                    anchors.top: parent.top
                    anchors.topMargin: 8
                }
                MouseArea {
                        anchors.fill: parent

                        onClicked: {
                            root.backRequested()
                        }
                    }
            }

            //text
            Item {
                id: textdia
                width: 142
                height: 24
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: textdiagnostic
                    text: qsTr("DIAGNOSTICS")
                    width: parent.width
                    height: parent.height
                    font.pixelSize: 20
                    color: "#FFF"
                    font.bold: true
                }
            }
        }

        //right area
        Item {
            id: rightarea
            width: 134
            height: 34
            anchors.right: parent.right

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: "#0C1518"
                border.width: 2
                border.color: "#2DD4BF"
            }
            Text {
                id: textservice
                text: qsTr("Service test")
                width: 76
                height: 16
                color: "#2DD4BF"
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 20
            }
            Image {
                id: imgright
                source: "../assets/images/diagnostic_icon/arrow_right.svg"
                fillMode: Image.PreserveAspectFit
                width: 12
                height: 12
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 20
            }

            MouseArea {
                    anchors.fill: parent

                    onClicked: {
                        root.serviceTestRequested()
                    }
                }

        }
    }

    //diagnotic session
    Item {
        id: diagnosticsession
        width: 984
        height: 82
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 63

        Text {
            id: session
            text: qsTr("Diagnostic Session")
            width: parent.width
            height: 17
            font.pixelSize: 14
            font.bold: true
            color: "#FFF"

        }

        //session item
        Item {
            id: sessionitem
            width: parent.width
            height: 59
            anchors.top: parent.top
            anchors.topMargin: 23

            Rectangle{
                anchors.fill: parent
                radius: 12
                color: "#14111B"
                border.width: 1
                border.color: "#2A2636"

            }
            Item {
                id: textsession
                width: 172
                height: 35
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 16

                Text {
                    id: textstatus
                    text: qsTr("Current session")
                    width: parent.width
                    height: 13
                    color: "#FFF"
                    font.pixelSize: 11
                }
                Text {
                    id: text2
                    text: qsTr("Extended Diagnostic Session (0x03)")
                    anchors.bottom: parent.bottom
                    font.bold: true
                    font.pixelSize: 15
                    color: "#FFF"
                    width: parent.width
                    height: 18
                }
            }

            Item {
                id: itemmid
                width: 114
                height: 15
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 515

                //dot
                Rectangle{
                    width: 8
                    height: 8
                    radius: 4
                    color: "#10B981" // if it not active then red color
                    anchors.verticalCenter: parent.verticalCenter

                }

                Text {
                    id: textsta
                    text: qsTr("Active")
                    anchors.left: parent.left
                    width: 37
                    height: parent.height
                    anchors.leftMargin: 14
                    font.pixelSize: 12
                    color: "#10B981"

                }

                Text {
                    id: texttime
                    text: qsTr("00:12:34")
                    anchors.left: textsta.right
                    anchors.leftMargin: 30
                    color: "#FFF"
                    width: 50
                    font.pixelSize: 12
                    height: parent.height
                }
            }

            //itemright
            Item {
                id: itemright
                width: 112
                height: 32
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 16

                Rectangle{
                    anchors.fill: parent
                    radius: 8
                    color: "#392222"
                    border.width: 1
                    border.color: "#EF4444"

                }
                Text {
                    id: aaa
                    text: qsTr("Exit session")
                    anchors.centerIn: parent
                    font.pixelSize: 13
                    color: "#EF4444"
                }
            }

        }

        //data
        Item {
            id: itemdata
            width: 984
            height: 167
            anchors.horizontalCenter: parent.horizontalCentere
            anchors.top: diagnosticsession.bottom
            anchors.topMargin: 14



            Text {
                id: vehicledata
                text: qsTr("Vehicle Data")
                width: parent.width
                height: 17
                font.pixelSize: 14
                font.bold: true
                color: "#FFF"

            }
            Item {
                id: specification
                width: parent.width
                height: 144
                anchors.bottom: parent.bottom


                Rectangle{
                    anchors.fill: parent
                    radius: 12
                    color: "#14111B"
                    border.width: 1
                    border.color: "#2A2636"

                }

                //4 data
                Item {
                    id: dataa
                    width: 952
                    height: 81
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 12

                    Row{
                        spacing: 0

                        VehicleDataCard {
                            id: temperatureCard

                            width: 238
                            height: 81

                            title: "TEMPERATURE"
                            value: "28.5"
                            unitText: "°C · Coolant"

                            valueColor: "#EF4444"
                            accentColor: "#EF4444"
                        }
                        VehicleDataCard {
                            id: humidityCard

                            width: 238
                            height: 81

                            title: "HUMIDITY"
                            value: "65"
                            unitText: "% · Cabin"

                            valueColor: "#F59E0B"
                            accentColor: "#F59E0B"
                        }
                        VehicleDataCard {
                            id: speedCard

                            width: 238
                            height: 81

                            title: "SPEED"
                            value: "42"
                            unitText: "km/h"

                            valueColor: "#FFFFFF"
                            accentColor: "#6B7280"
                        }
                        VehicleDataCard {
                            id: batteryCard

                            width: 238
                            height: 81

                            title: "BATTERY"
                            value: "13.8"
                            unitText: "V · 12V rail"

                            valueColor: "#10B981"
                            accentColor: "#10B981"
                        }

                    }
                }

                //button read data
                Item {
                    id: buttonread
                    width: 134
                    height: 29
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 5

                    Rectangle{
                        anchors.fill: parent
                        border.width: 1
                        border.color: "#2DD4BF"
                        color: "#2F3B39"
                        radius: 8
                    }
                    Text {
                        id: textbutton
                        text: qsTr("Read data (0x22)")
                        anchors.centerIn: parent
                        font.pixelSize: 12
                        font.bold: true
                        color: "#2DD4BF"
                    }

                }

            }

        }

    }
    //console fault code
    Item {
        id: faultcode
        width: 984
        height: 260
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom

        Text {
            id: fault
            text: qsTr("Fault Codes (DTC)")
            width: parent.width
            height: 17
            font.pixelSize: 14
            font.bold: true
            color: "#FFF"

        }

        Item {
            id: consolefault
            width: parent.width
            height: 184
            anchors.top: fault.bottom
            anchors.topMargin: 7

            Rectangle{
                anchors.fill: parent
                radius: 12
                border.width: 1
                border.color: "#2A2636"
                color: "#14111B"

            }

            Item {
                id: title

                width: parent.width
                height: 28

                Rectangle {
                    anchors.fill: parent
                    color: "#1C1924"

                    radius: 12
                }

                Rectangle {
                    width: parent.width
                    height: 12

                    anchors.bottom: parent.bottom

                    color: "#1C1924"
                }

                Text {
                    id: textcode
                    text: qsTr("CODE")
                    font.pixelSize: 10
                    color: "#1EFF00"
                    font.bold: true
                    width: 120
                    height: 12
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                }
                Text {
                    id: textdes
                    text: qsTr("DESCRIPTION")
                    font.pixelSize: 10
                    color: "#1EFF00"
                    font.bold: true
                    width: 752
                    height: 12
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: textcode.right

                }
                Text {
                    id: textstat
                    text: qsTr("STATUS")
                    font.pixelSize: 10
                    color: "#1EFF00"
                    font.bold: true
                    width: 80
                    height: 12
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: textdes.right
                }
            }

            //console
            // ── DTC LIST ────────────────────────────────────────
              ListView {
                  id: dtcList

                  anchors.left: parent.left
                  anchors.right: parent.right
                  anchors.top: title.bottom
                  anchors.bottom: parent.bottom

                  clip: true

                  model: ListModel {

                      ListElement {
                          code: "0x123456"
                          description: "Fan motor - overcurrent detected"
                          status: "Active"
                          statusColor: "#EF4444"
                      }

                      ListElement {
                          code: "0x234567"
                          description: "Door sensor - intermittent open circuit"
                          status: "Stored"
                          statusColor: "#F59E0B"
                      }

                      ListElement {
                          code: "0x345678"
                          description: "Coolant temperature sensor fault"
                          status: "Stored"
                          statusColor: "#F59E0B"
                      }

                      ListElement {
                          code: "0x456789"
                          description: "Battery voltage below threshold"
                          status: "Active"
                          statusColor: "#EF4444"
                      }

                      ListElement {
                          code: "0x567890"
                          description: "Brake pressure sensor error"
                          status: "Stored"
                          statusColor: "#F59E0B"
                      }

                      ListElement {
                          code: "0x678901"
                          description: "CAN communication timeout"
                          status: "Active"
                          statusColor: "#EF4444"
                      }
                  }

                  delegate: DTCItem {
                      width: dtcList.width
                      height: 39

                      code: model.code
                      description: model.description
                      status: model.status
                      statusColor: model.statusColor
                  }
              }
        }

        //button
        Item {
            id: button
            width: 345
            height: 34
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 11

            //button read DTC
            Item {
                id: buttonreaddtc
                width: 148
                height: 34

                Rectangle{
                    color: "#1C1924"
                    border.width: 1
                    border.color: "#2A2636"
                    anchors.fill: parent
                    radius: 8

                }
                Text {
                    id: textbutton1
                    text: qsTr("Read DTC (0x19)")
                    anchors.centerIn: parent
                    font.pixelSize: 13
                    font.bold: true
                    color: "#fff"
                }
            }

            //button clear DTC
            Item {
                id: buttoncleardtc
                width: 148
                height: 34
                anchors.right: parent.right

                Rectangle{
                    color: "#2E2626"
                    border.width: 1
                    border.color: "#EF4444"
                    anchors.fill: parent
                    radius: 8

                }
                Text {
                    id: textbutton2
                    text: qsTr("Clear DTC (0x14)")
                    anchors.centerIn: parent
                    font.pixelSize: 13
                    font.bold: true
                    color: "#EF4444"
                }
            }
        }
    }

}
