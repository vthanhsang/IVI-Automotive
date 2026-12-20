import QtQuick
import "../components"
import Qt5Compat.GraphicalEffects
import theme 1.0

Item {
    id: home
    // ── Trạng thái xe
    readonly property bool online: vehicleController.online
    readonly property bool bodyOnline: vehicleController.bodyOnline
    property int    batteryLevel: vehicleController.potPercent
    property bool   lightOn:      vehicleController.ledOn
    property bool doorOpen:    vehicleController.doorOpen
    property real   cabinTemp:    vehicleController.temperature
    property int    cabinHumidity: vehicleController.humidity
    readonly property int doorAngleOpen: 90
    readonly property bool doorMoving: vehicleController.doorAngle !== (doorOpen ? doorAngleOpen : 0)

    property int speedLimit: 120
    readonly property bool overSpeed: online && vehicleController.speed > speedLimit

    // ── Màu theo trạng thái ──
    readonly property color colorGood:    "#10B981"  // xanh lá
    readonly property color colorWarn:    "#FBBF24"  // vàng
    readonly property color colorDanger:  "#EF4444"  // đỏ
    readonly property color colorNeutral: "#00D9F2"  // cyan


    OverspeedAlert {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 108
    }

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
        AmbientBackground {
            anchors.fill: parent
            dark: Theme.isDark          // đổi tên theo property theme của bạn
        }
        RoadLines {
            anchors.fill: parent
            speed: vehicleController.speed  // hoặc số cố định để test
        }
    }

    Image {
        id: car
        anchors.horizontalCenter: parent.horizontalCenter
        y: 320
        source: "../assets/images/home_icon/car_icon.png"

        SequentialAnimation on y {
            running: vehicleController.speed > 0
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
            text: home.online ? vehicleController.speed : "--"
            font.bold: true
            font.pixelSize: 36
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 16
            color: home.overSpeed ? colorDanger : Theme.homeTextPrimary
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
                color: home.overSpeed ? colorDanger : colorGood
                radius: 6
                anchors.verticalCenter: parent.verticalAlignment
                anchors.top: parent.top
                anchors.topMargin: 5.5

            }
            Text {
                id: textmaxunit
                text: qsTr("MAX ") + home.speedLimit
                color: home.overSpeed ? colorDanger : colorGood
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
                    text: qsTr("Da Nang VN")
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

    // Trạng thái kết nối server (Tailscale)
    Rectangle {
        id: serverBadge
        anchors.right: parent.right
        anchors.rightMargin: 40
        anchors.top: parent.top
        anchors.topMargin: 106
        height: 28
        width: serverBadgeRow.width + 24
        radius: 14
        color: Theme.homePanelBackground
        border.width: 1
        border.color: Theme.homePanelBorder
        opacity: 0.85

        Row {
            id: serverBadgeRow
            anchors.centerIn: parent
            spacing: 7

            Rectangle {
                width: 8
                height: 8
                radius: 4
                anchors.verticalCenter: parent.verticalCenter
                color: serverConfig.serverOnline ? home.colorGood : home.colorWarn
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.homeTextPrimary
                font.pixelSize: 12
                font.weight: Font.Medium
                text: serverConfig.serverOnline ? qsTr("Server online") : qsTr("Server offline")
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !serverConfig.serverOnline
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                aiAssistant.connectToServer()
                serverConfig.testConnection()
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

        Row {
            spacing: 12

            // Pin: <=20 đỏ, <=50 vàng, còn lại xanh
            StatusCard {
                id: card1
                iconSource: "../assets/images/home_icon/battery_icon.svg"
                titleText: "Battery Level"
                valueText: home.online ? batteryLevel + "%" : "--"
                color_icon: !home.online ? colorNeutral
                          : batteryLevel <= 20 ? colorDanger
                          : batteryLevel <= 50 ? colorWarn
                          : colorGood
                valueColor: color_icon
            }

            // Đèn: bật = vàng, tắt = cyan, mất Body ECU = cyan "--"
            StatusCard {
                id: card2
                iconSource: "../assets/images/home_icon/light.svg"
                titleText: "Cabin Light"
                valueText: !home.bodyOnline ? "--"
                         : lightOn ? "Light On" : "Light Off"
                color_icon: (home.bodyOnline && lightOn) ? colorWarn : colorNeutral
                valueColor: (home.bodyOnline && lightOn) ? colorWarn : Theme.cardTextValue
                MouseArea {
                    anchors.fill: parent
                    enabled: home.bodyOnline
                    onClicked: vehicleController.setLed(!vehicleController.ledOn)
                }
            }

            // Cửa: khóa = xanh, mở = đỏ
            StatusCard {
                id: card3
                iconSource: "../assets/images/home_icon/lockdoor_icon.svg"
                titleText: "Door"
                valueText: !home.bodyOnline ? "--"
                         : doorMoving ? (doorOpen ? "Opening…" : "Closing…")
                         : doorOpen ? "Door Open" : "Door Closed"
                color_icon: !home.bodyOnline ? colorNeutral
                          : doorMoving ? colorWarn
                          : doorOpen ? colorDanger : colorGood
                valueColor: !home.bodyOnline ? Theme.cardTextValue
                          : doorMoving ? colorWarn
                          : doorOpen ? colorDanger : Theme.cardTextValue
                MouseArea {
                    anchors.fill: parent
                    enabled: home.bodyOnline
                    onClicked: vehicleController.setDoor(!vehicleController.doorOpen)
                }
            }

            // Điều hòa: lạnh xanh dương, vừa cyan, nóng cam
            StatusCard {
                id: card4
                iconSource: "../assets/images/home_icon/climate_icon.svg"
                titleText: "Climate Control"
                valueText: (home.online && vehicleController.climateValid)
                           ? cabinTemp.toFixed(0) + "°C · " + cabinHumidity + "%" : "--"
                color_icon: !(home.online && vehicleController.climateValid) ? colorNeutral
                          : cabinTemp < 18 ? "#3B82F6"
                          : cabinTemp > 26 ? "#F97316"
                          : colorNeutral
            }
        }
    }

}
