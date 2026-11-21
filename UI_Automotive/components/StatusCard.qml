import QtQuick
import QtQuick.Effects
import theme 1.0

Item {
    id: statuscard

    property color color_icon: "#00D9F2"
    property color valueColor: Theme.cardTextValue   // màu chữ giá trị (mặc định như cũ)

    property string iconSource: ""
    property string titleText: ""
    property string valueText: ""

    width: 203
    height: 73

    // BACKGROUND
    Rectangle {
        anchors.fill: parent
        color: Theme.cardBackground
        border.width: 1
        border.color: Theme.cardBorder
        opacity: 0.6
        radius: 16
    }

    // ICON
    Item {
        id: icon
        width: 40
        height: 40
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter

        // Icon background
        Rectangle {
            anchors.fill: parent
            radius: 20
            color: statuscard.color_icon
            opacity: 0.149

            Behavior on color { ColorAnimation { duration: 300 } }
        }

        // Icon image (ẩn đi, MultiEffect bên dưới sẽ vẽ lại với màu mới)
        Image {
            id: image_icon
            source: statuscard.iconSource
            width: 24
            height: 24
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
            visible: false
        }

        MultiEffect {
            source: image_icon
            anchors.fill: image_icon
            colorization: 1.0
            colorizationColor: statuscard.color_icon

            Behavior on colorizationColor { ColorAnimation { duration: 300 } }
        }
    }

    // TEXT
    Item {
        id: textstatus
        width: 120
        height: 36
        anchors.left: icon.right
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter

        Text {
            id: namestatus
            text: statuscard.titleText
            color: Theme.cardTextTitle
            font.pixelSize: 12
            anchors.top: parent.top
        }

        Text {
            id: textnum
            text: statuscard.valueText
            color: statuscard.valueColor
            font.pixelSize: 16
            anchors.bottom: parent.bottom

            Behavior on color { ColorAnimation { duration: 300 } }
        }
    }
}