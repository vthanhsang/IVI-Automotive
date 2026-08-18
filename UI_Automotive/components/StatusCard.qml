import QtQuick 2.12

Item {
    id: statuscard

    property string color_icon: "#10B981"
    property string color_background: "#0C101B"
    property string color_text: "#FFFFFF"

    property string iconSource: ""
    property string titleText: ""
    property string valueText: ""


    width: 203
    height: 73

    // BACKGROUND

    Rectangle {
        anchors.fill: parent

        color: color_background

        border.width: 1
        border.color: "#1C2436"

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

            color: color_icon

            opacity: 0.149
        }


        // Icon image
        Image {
            id: image_icon

            source: statuscard.iconSource

            width: 24
            height: 24

            anchors.centerIn: parent

            fillMode: Image.PreserveAspectFit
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


        // Title
        Text {
            id: namestatus

            text: statuscard.titleText

            color: color_text

            font.pixelSize: 12

            anchors.top: parent.top
        }


        // Value
        Text {
            id: textnum

            text: statuscard.valueText

            color: color_text

            font.pixelSize: 16

            anchors.bottom: parent.bottom
        }
    }
}
