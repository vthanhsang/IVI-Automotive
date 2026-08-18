import QtQuick 2.12
import "../components"
Item {
    id: home

    anchors.fill: parent

    //background
    Rectangle {
        anchors.fill: parent
        color: "#000000"

        Image {
            anchors.fill: parent
            source: "../assets/images/home_icon/glow_background_icon.svg"
            fillMode: Image.PreserveAspectCrop
        }
    }
    //line
    Image {
        id: line1
        width: 483
        height: 153
        source: "../assets/images/home_icon/lane-left-icon.svg"
        rotation: 142
        x: -50
        y: 53
    }

    //time and weather
    Item{
        width: 848
        height: 79
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 32

        Item {
            property date currentTime: new Date()

            id: time
            width: 135
            height: 79

            Timer {
                interval: 1000
                running: true
                repeat: true

                onTriggered: {
                    time.currentTime = new Date()
                    }
                 }

                Text {
                    id: texttime
                    text: Qt.formatTime(
                         time.currentTime,
                         "hh:mm"
                    )
                    font.pixelSize: 48
                    color: "#FFF"
                    width: parent.width
                    height: 58
                }
                Text {
                    id: textday
                    text: Qt.formatDate(
                        time.currentTime,
                        "dddd, MMMM d"
                    )
                font.pixelSize: 14
                color: "#FFF"
                anchors.bottom: parent.bottom
                width: time.width
            }
        }
        Item {
            id: forecast
            width: 166
            height: 62
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            Rectangle{
                width: 166
                height: 62
                color: "#0C101B"
                radius: 16
                border.width: 1
                border.color: "#1C2436"
            }
            Image {
                id: forecast_icon
                source: "../assets/images/home_icon/weather_icon.svg"
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 16
            }
            Item {
                id: weather
                width: 98
                height: 38
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 12
                Text {
                    id: textweather
                    text: qsTr("16°C")
                    width: parent.width
                    font.pixelSize: 18
                    height: 22
                    color: "#FFF"
                }
                Text {
                    id: textlocation
                    text: qsTr("Da Nang Viet Nam")
                    font.pixelSize: 12
                    width: parent.width
                    anchors.top: textweather.bottom
                    color: "#FFF"
                }
            }
        }
    }

    //cardstatus
    Item {
        id: cardstatus
        width: 848
        height: 72
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24

        Row{
            spacing: 12
            StatusCard {
                iconSource: "../assets/images/home_icon/battery_icon.svg"
                titleText: "Battery Level"
                valueText: "84%"
            }
            StatusCard{
                iconSource: "../assets/images/home_icon/range_icon.svg"
                titleText: "Est. Range"
                valueText: "380 km"
            }
            StatusCard{
                iconSource: "../assets/images/home_icon/lockdoor_icon.svg"
                titleText: "Vehicle Security"
                valueText: "Doors Locked"
            }
            StatusCard{
                iconSource: "../assets/images/home_icon/climate_icon.svg"
                titleText: "Climate Control"
                valueText: "21.5°C Auto"
            }
        }
    }

}
