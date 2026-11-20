import QtQuick
import "../components"
import Qt5Compat.GraphicalEffects
import theme 1.0

Item {
    id: home

    anchors.fill: parent

    //background
    Rectangle {
        anchors.fill: parent
        color: Theme.background

        Image {
            anchors.fill: parent
            source: Theme.isDark ? "../assets/images/home_icon/back4.png"
                                 : "../assets/images/home_icon/back3.png"
            fillMode: Image.PreserveAspectCrop
        }
        RoadLines {
            anchors.fill: parent
            speed: vehicleController.speed   // hoặc số cố định để test
        }
    }

    Image {
        id: car
        anchors.horizontalCenter: parent.horizontalCenter
        y: 320
        source: "../assets/images/home_icon/car_icon.png"

        SequentialAnimation on y {
            running: road.speed > 0
            loops: Animation.Infinite
            NumberAnimation { to: 322; duration: 900; easing.type: Easing.InOutSine }
            NumberAnimation { to: 320; duration: 900; easing.type: Easing.InOutSine }
        }
    }


    //kilometer
    Item {
        id: kilometer
        width: 101
        height: 114
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 32
        Rectangle{
            anchors.fill: parent
            color: Theme.homePanelBackground
            radius: 18
            opacity: 0.6
            border.width: 1
            border.color: Theme.homePanelBorder

        }
        Text {
            id: textkilometer
            width: 50
            height: 44
            text: qsTr("80")
            font.bold: true
            font.pixelSize: 36
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 16
            color: Theme.homeTextPrimary
            horizontalAlignment: Text.AlignHCenter
        }
        Text {
            id: textunit
            text: qsTr("KM/H")
            color: Theme.homeTextSecondary
            font.pixelSize: 11
            width: 30
            height: 13
            anchors.top: textkilometer.bottom
            anchors.topMargin: 4
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
        }

        Item {
            id: textdot
            width: 53
            height: 17
            anchors.top: textunit.bottom
            anchors.topMargin: 4
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle{
                id: dot
                x: 0
                width: 6
                height: 6
                color: "#10B981"
                radius: 6
                anchors.verticalCenter: parent.verticalAlignment
                anchors.top: parent.top
                anchors.topMargin: 5.5

            }
            Text {
                id: textmaxunit
                text: qsTr("MAX 80")
                color: "#10B981"
                font.pixelSize: 13
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.left: dot.right
                anchors.leftMargin: 4


            }
        }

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
                    font.bold: true
                    font.pixelSize: 48
                    color: Theme.homeTextPrimary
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
                color: Theme.homeTextSecondary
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
                color: Theme.homePanelBackground
                radius: 16
                border.width: 1
                border.color: Theme.homePanelBorder
                opacity: 0.6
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
                    text: weatherController.temperatureText
                    width: parent.width
                    font.pixelSize: 18
                    height: 22
                    color: Theme.homeTextPrimary
                }
                Text {
                    id: textlocation
                    text: qsTr("Da Nang Viet Nam")
                    font.pixelSize: 12
                    width: parent.width
                    anchors.top: textweather.bottom
                    color: Theme.homeTextSecondary
                }
            }
        }
    }

    //turn-by-turn guidance (từ Navigation)
    NavGuidanceCard {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 36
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
                id:card1
                iconSource: "../assets/images/home_icon/battery_icon.svg"
                color_icon: "#10B981"
                titleText: "Battery Level"
                valueText: "84%"
            }
            StatusCard{
                id:card2
                iconSource: "../assets/images/home_icon/light.svg"
                color_icon: "#00D9F2"
                titleText: "Cabin Light"
                valueText: "Light Off"
            }
            StatusCard{
                id:card3
                iconSource: "../assets/images/home_icon/lockdoor_icon.svg"
                color_icon: "#00D9F2"
                titleText: "Vehicle Security"
                valueText: "Doors Locked"
            }
            StatusCard{
                id:card4
                iconSource: "../assets/images/home_icon/climate_icon.svg"
                color_icon: "#00D9F2"
                titleText: "Climate Control"
                valueText: "21.5°C"
            }
        }
    }

}
