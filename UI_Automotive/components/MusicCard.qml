import QtQuick 2.12
import theme 1.0

Item{
    property string musicImage: ""
    property string musicName: ""
    property string artistName: ""
    property string musicTime: ""
    property bool selected: false

    id:musiccard
    width: 304
    height: 76

    Rectangle{
        anchors.fill: parent
        radius: 16
        color: Theme.musicCardBackground
        border.width: 1
        border.color: musiccard.selected
                            ? Theme.musicCardBorderSelected
                            : Theme.musicCardBorder
    }

    Image {
        id: musicimage
        source: Theme.musicCardImage
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 16
    }

    Item {
        id: textmusic
        width: 161
        height: 34
        anchors.left: musicimage.right
        anchors.top: parent.top
        anchors.leftMargin: 16
        anchors.topMargin: 16

        Text {
            id: namemusic
            width: parent.width
            height: 17
            text: musiccard.musicName
            color: Theme.musicCardTitle
            font.pixelSize: 14
            elide: Text.ElideRight
        }
        Text {
            id: nameartist
            text: musiccard.artistName
            anchors.bottom: parent.bottom
            font.pixelSize: 11
            color: Theme.musicCardArtist
            elide: Text.ElideRight
        }
    }

    Text {
        id: timemusic
        text: musiccard.musicTime
        font.pixelSize: 14
        color: Theme.musicCardTime
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
    }

}
