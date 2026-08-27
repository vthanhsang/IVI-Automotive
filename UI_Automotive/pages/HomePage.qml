import QtQuick 2.12
import "../components"
import QtGraphicalEffects 1.12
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
            source: "../assets/images/home_icon/glow_background_icon.svg"
            fillMode: Image.PreserveAspectCrop
        }
    }

    //midline with animation
    Item {
        id: roadLine

        width: 2
        height: 492

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        clip: true
        Column {
            id: dashColumn
            spacing: 20
            Repeater {
                model: 14

                Rectangle {
                    width: 2
                    height: 25
                    radius: 1
                    color: "#00AFC0"
                }
            }

            NumberAnimation on y {
                from: 0
                to: 45        // đúng bằng 1 chu kỳ (dash 25 + spacing 20)
                duration: 600 // tốc độ mượt hơn, chỉnh theo ý muốn
                loops: Animation.Infinite
                easing.type: Easing.Linear  // Linear là đúng cho chuyển động đều
            }
        }
    }
    // LEFT OUTER
    Image {
        id: lineleft
        x: 23
        y: 197
        width: 483
        height: 153
        source: "../assets/images/home_icon/lane-left-icon.svg"
        rotation: 140
    }

    // LEFT INNER
    Image {
        id: lineleftinner
        x: 152
        y: 227
        width: 430
        height: 93
        source: "../assets/images/home_icon/lane-right-inner.svg"
        rotation: 95
    }

    // RIGHT OUTER
    Image {
        id: lineright
        x: parent.width - lineleft.x - width
        y: lineleft.y
        width: lineleft.width
        height: lineleft.height
        source: "../assets/images/home_icon/lane-left-icon.svg"
        rotation: -140
        mirror: true
    }

    // RIGHT INNER
    Image {
        id: linerightinner
        x: parent.width - lineleftinner.x - width
        y: lineleftinner.y
        width: lineleftinner.width
        height: lineleftinner.height
        source: "../assets/images/home_icon/lane-right-inner.svg"
        rotation: -95
        mirror: true
    }

    //carsub
    Image {
        id: carsub
        source: "../assets/images/home_icon/carblur_icon.png"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 128
    }
    //Car
    Image{
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 250
        source: "../assets/images/home_icon/car_icon.png"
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
                iconSource: "../assets/images/home_icon/range_icon.svg"
                color_icon: "#00D9F2"
                titleText: "Est. Range"
                valueText: "380 km"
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
                valueText: "21.5°C Auto"
            }
        }
    }

}
