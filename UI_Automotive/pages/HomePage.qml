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
            source: "../assets/images/home_icon/glow_background_icon.svg"
            fillMode: Image.PreserveAspectCrop
        }
    }

    //road dashes with perspective
    Item {
        id: road
        anchors.fill: parent

        property real speed: 80         // km/h
        property real phase: 0
        readonly property int  dashCount: 8
        readonly property real horizonY: 68    // chỗ các vạch bắt đầu xuất hiện (xa)
        readonly property real bottomY: 560    // chỗ vạch biến mất (gần)

        // chạy theo frame, tốc độ phụ thuộc speed
        FrameAnimation {
            running: road.speed > 0
            onTriggered: road.phase = (road.phase + frameTime * road.speed / 80 * 2.5) % 1
        }

        // vạch giữa
        Repeater {
            model: road.dashCount
            Rectangle {
                property real t: ((index + road.phase) / road.dashCount) % 1  // 0 = xa, 1 = gần
                property real f: t * t

                x: road.width / 2 - width / 2
                y: road.horizonY + (road.bottomY - road.horizonY) * f
                width: 2 + 4 * f
                height: 6 + 46 * f
                radius: width / 2
                color: "#00AFC0"
                opacity: Math.min(1, t * 4)      // mờ dần ở xa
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

    Image {
        id: car
        anchors.horizontalCenter: parent.horizontalCenter
        y: 250
        source: "../assets/images/home_icon/car_icon.png"

        SequentialAnimation on y {
            running: road.speed > 0
            loops: Animation.Infinite
            NumberAnimation { to: 252; duration: 900; easing.type: Easing.InOutSine }
            NumberAnimation { to: 250; duration: 900; easing.type: Easing.InOutSine }
        }
    }

    // xe phía trước
    Image {
        id: carsub
        source: "../assets/images/home_icon/carblur_icon.png"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 128
        transformOrigin: Item.Bottom

        SequentialAnimation {
            running: road.speed > 0
            loops: Animation.Infinite
            ParallelAnimation {
                NumberAnimation { target: carsub; property: "scale"; to: 1.05; duration: 3000; easing.type: Easing.InOutSine }
                NumberAnimation { target: carsub; property: "y"; to: 134; duration: 3000; easing.type: Easing.InOutSine }
            }
            ParallelAnimation {
                NumberAnimation { target: carsub; property: "scale"; to: 0.97; duration: 3000; easing.type: Easing.InOutSine }
                NumberAnimation { target: carsub; property: "y"; to: 126; duration: 3000; easing.type: Easing.InOutSine }
            }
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
