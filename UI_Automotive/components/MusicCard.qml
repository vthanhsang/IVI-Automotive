import QtQuick
import Qt5Compat.GraphicalEffects
import theme 1.0

Item {
    id: root

    implicitWidth: 304
    implicitHeight: 76

    // url để đường dẫn tương đối được tính theo file đang gán giá trị (MusicPage)
    property url musicImage
    property string musicName: ""
    property string artistName: ""
    property string musicTime: ""
    property bool selected: false
    property bool playing: false

    // ---------------- BACKGROUND ----------------
    Rectangle {
        id: bg
        anchors.fill: parent
        radius: 20
        color: root.selected ? Theme.mpItemBgSelected : Theme.mpItemBg
        border.width: root.selected ? 2 : 1
        border.color: root.selected ? Theme.mpItemStrokeSelected : Theme.mpItemStroke

        Behavior on color { ColorAnimation { duration: 150 } }
    }

    // glow nhẹ cho card đang chọn
    RectangularGlow {
        anchors.fill: bg
        z: -1
        visible: root.selected
        glowRadius: 10
        spread: 0.05
        color: "#2F80ED"
        opacity: Theme.isDark ? 0.35 : 0.2
        cornerRadius: bg.radius + glowRadius
    }

    // ---------------- THUMBNAIL ----------------
    Item {
        id: thumb
        width: 56
        height: 56
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter

        Image {
            id: thumbImg
            anchors.fill: parent
            source: root.musicImage
            sourceSize: Qt.size(112, 112)
            fillMode: Image.PreserveAspectCrop
            visible: false
        }
        Rectangle {
            id: thumbMask
            anchors.fill: parent
            radius: 14
            visible: false
        }
        OpacityMask {
            anchors.fill: parent
            source: thumbImg
            maskSource: thumbMask
        }
    }

    // ---------------- TIME + EQUALIZER ----------------
    Row {
        id: rightRow
        spacing: 10
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter

        Text {
            text: root.musicTime
            visible: root.musicTime !== ""
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 15
            color: root.selected ? Theme.mpTextPrimary : Theme.mpItemTime
        }

        // 3 thanh equalizer, chỉ nhảy khi đang phát bài này
        Item {
            id: eq
            width: 15
            height: 16
            visible: root.selected
            anchors.verticalCenter: parent.verticalCenter

            Row {
                spacing: 2
                anchors.bottom: parent.bottom

                Repeater {
                    model: 3

                    Item {
                        width: 3
                        height: 16

                        Rectangle {
                            id: bar
                            width: 3
                            height: 6
                            radius: 1.5
                            color: "#2F80ED"
                            anchors.bottom: parent.bottom

                            SequentialAnimation on height {
                                running: root.selected && root.playing
                                loops: Animation.Infinite
                                NumberAnimation { to: 16; duration: 280 + index * 110 }
                                NumberAnimation { to: 5;  duration: 280 + index * 110 }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---------------- TITLE / ARTIST ----------------
    Column {
        anchors.left: thumb.right
        anchors.leftMargin: 14
        anchors.right: rightRow.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Text {
            width: parent.width
            text: root.musicName
            elide: Text.ElideRight
            font.pixelSize: 17
            font.weight: Font.DemiBold
            color: Theme.mpTextPrimary
        }

        Text {
            width: parent.width
            text: root.artistName
            elide: Text.ElideRight
            font.pixelSize: 14
            color: Theme.mpItemArtist
        }
    }
}
