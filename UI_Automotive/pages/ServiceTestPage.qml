import QtQuick 2.12
import QtQuick.Controls 2.12
import theme 1.0
import "../components"
Item{
    id: root

    signal backDia

    width: 1024
    height: 600

    Rectangle{
        anchors.fill: parent
        color: "#0B090E"
    }


    //header
    Item {
        id: header
        width: 984
        height: 39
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
                width: 88
                height: 33
                anchors.verticalCenter: parent.verticalCenter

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
                            root.backDia()
                        }
                    }
            }

            //text
            Item {
                id: text
                width: 130
                height: 39
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: textdiagnostic
                    text: qsTr("SERVICE TEST")
                    width: parent.width
                    height: 22
                    font.pixelSize: 20
                    color: "#FFF"
                    font.bold: true
                }
                Text {
                    id: textsub
                    text: qsTr("Actuator & CAN")
                    anchors.bottom: parent.bottom
                    font.pixelSize: 12
                    color: "#fff"
                }
            }
        }
    }

    //panel container

    Item {
        id: container
        width: 984
        height: 393
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 75


        //side left
        Item {
            id: leftside
            width: 484
            height: parent.height

            //text actuator
            Text {
                id: textactuator
                text: qsTr("ACTUATOR TEST")
                color: "#FFF"
                font.pixelSize: 11
            }

            //actuator list
            Item {
                id: aclist
                width: parent.width
                height: 238
                anchors.top: textactuator.bottom
                anchors.topMargin: 12

                //fan
                ServiceTestControl {
                    id: fanControl

                    width: parent.width

                    title: "Fan"
                    active: false
                }

                //cabin light
                ServiceTestControl {
                    anchors.top: fanControl.bottom
                    anchors.topMargin: 10
                    id: cabinLightControl

                    width: parent.width

                    title: "Cabin light"
                    active: false
                }

                //door lock
                // ── Door lock ─────────────────────────────────────────────
                Item {
                    id: doorlock

                    width: 484
                    height: 56

                    anchors.top: cabinLightControl.bottom
                    anchors.topMargin: 10

                    // ── Door state ─────────────────────────────────────
                    property bool isOpen: false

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

                        // Title
                        Text {
                            id: titleText

                            text: qsTr("Door lock")

                            font.pixelSize: 14
                            font.bold: true

                            color: "#FFFFFF"

                            anchors.left: parent.left
                            anchors.top: parent.top
                        }

                        // Status
                        Text {
                            id: statusText

                            text: doorlock.isOpen
                                  ? "Status: OPEN"
                                  : "Status: CLOSED"

                            font.pixelSize: 11

                            color: doorlock.isOpen
                                   ? "#10B981"
                                   : "#10B981"

                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                        }
                    }

                    // ── Buttons ────────────────────────────────────────
                    Item {
                        id: buttons

                        width: 136
                        height: 31

                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 12

                        // ── OPEN ───────────────────────────────────────
                        Item {
                            id: btopen

                            width: 64
                            height: 31

                            anchors.left: parent.left

                            Rectangle {
                                anchors.fill: parent

                                radius: 8

                                color: doorlock.isOpen
                                       ? "#10B981"
                                       : "#1C1924"
                            }

                            Text {
                                id: textopen

                                text: qsTr("Open")

                                anchors.centerIn: parent

                                font.pixelSize: 12
                                font.bold: doorlock.isOpen

                                color: doorlock.isOpen
                                       ? "#FFFFFF"
                                       : "#8A8795"
                            }

                            MouseArea {
                                anchors.fill: parent

                                onClicked: {
                                    doorlock.isOpen = true
                                }
                            }
                        }

                        // ── CLOSE ──────────────────────────────────────
                        Item {
                            id: btclose

                            width: 64
                            height: 31

                            anchors.right: parent.right

                            Rectangle {
                                anchors.fill: parent

                                radius: 8

                                color: !doorlock.isOpen
                                       ? "#10B981"
                                       : "#1C1924"
                            }

                            Text {
                                id: textclose

                                text: qsTr("Close")

                                anchors.centerIn: parent

                                font.pixelSize: 12
                                font.bold: !doorlock.isOpen

                                color: !doorlock.isOpen
                                       ? "#FFFFFF"
                                       : "#8A8795"
                            }

                            MouseArea {
                                anchors.fill: parent

                                onClicked: {
                                    doorlock.isOpen = false
                                }
                            }
                        }
                    }
                }




            }


        }



        //side right

        CANMonitor {
            id: canMonitor

            width: 484
            height: 330

            anchors.right: parent.right

            live: true
        }



    }

    //button
    Item {
        id: btns
        width: 249
        height: 36
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 20
        anchors.bottomMargin: 47

        Row{

            spacing: 8
            Item {
                id: button1
                width: 71
                height: 36

                Rectangle{
                    anchors.fill: parent
                    color: "#1C1924"
                    radius: 8

                }
                Text {
                    id: textpause
                    text: qsTr("Pause")
                    anchors.centerIn: parent
                    font.pixelSize: 13
                    font.bold: true
                    color: "#fff"
                }
            }
            Item {
                id: button2
                width: 66
                height: 36


                Rectangle{
                    anchors.fill: parent
                    color: "#1C1924"
                    radius: 8

                }
                Text {
                    id: textdlear
                    text: qsTr("Clear")
                    anchors.centerIn: parent
                    font.pixelSize: 13
                    font.bold: true
                    color: "#fff"
                }
            }
            Item {
                id: button3
                width: 96
                height: 36
                Rectangle{
                    anchors.fill: parent
                    color: "#171313"
                    radius: 8
                    border.width: 1
                    border.color: "#EF4444"

                }
                Text {
                    id: textreset
                    text: qsTr("ECU reset")
                    anchors.centerIn: parent
                    font.pixelSize: 13
                    font.bold: true
                    color: "#EF4444"
                }

            }

        }
    }



}
