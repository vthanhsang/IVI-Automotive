import QtQuick
import theme 1.0

// Thẻ chỉ đường trên Home: "300 m → Rẽ trái" + quãng đường/thời gian còn lại.
// Tự hiện khi NavigationPage đang dẫn đường, tự ẩn khi dừng/đến nơi.
Item {
    id: card

    width: 360
    height: 72

    opacity: navigationState.active ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        NumberAnimation { duration: 250 }
    }

    // nền (cùng phong cách panel kilometer)
    Rectangle {
        anchors.fill: parent
        color: Theme.homePanelBackground
        radius: 16
        opacity: 0.75
        border.width: 1
        border.color: Theme.homePanelBorder
    }

    // icon hướng rẽ
    Rectangle {
        id: iconBg

        width: 48
        height: 48
        radius: 24

        color: "#2200D9F2"
        border.width: 1
        border.color: "#6600D9F2"

        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter

        Text {
            text: navigationState.maneuverIcon
            color: "#00D9F2"
            font.pixelSize: 28
            font.bold: true
            anchors.centerIn: parent
        }
    }

    Column {
        anchors.left: iconBg.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter

        spacing: 2

        // "300 m → Rẽ trái" / "Đi thẳng" / "Đến nơi"
        Text {
            width: parent.width

            text: navigationState.maneuverDistance + " → " + navigationState.maneuverLabel
            color: Theme.homeTextPrimary

            font.pixelSize: 20
            font.bold: true

            elide: Text.ElideRight
        }

        // "12.3 km · 25 min"
        Text {
            width: parent.width

            text: navigationState.remainingDistance + "  ·  " + navigationState.remainingTime
            color: Theme.homeTextSecondary

            font.pixelSize: 12

            elide: Text.ElideRight
        }
    }
}
