import QtQuick
import theme 1.0
import "../components"
import Qt5Compat.GraphicalEffects

Item{
    id: musicpage

    anchors.fill: parent

    // mm:ss from milliseconds
    function fmt(ms) {
        if (!(ms > 0))
            return "0:00"
        var s = Math.floor(ms / 1000)
        var m = Math.floor(s / 60)
        s = s % 60
        return m + ":" + (s < 10 ? "0" : "") + s
    }

    Rectangle{
        anchors.fill: parent
        color: Theme.background
        border.width: 1
        border.color: Theme.strokemusic
    }

    //mainmusic
    Item{
        id: music
        width: 485
        height: 570
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 32

        Rectangle{
            anchors.fill: parent
            color: Theme.backgroundmusic
            radius: 32
        }

        Image {
            id: imagemusic
            width: 194
            height: 149
            source: "../assets/images/music_icon/album_icon.png"
            fillMode: Image.PreserveAspectCrop
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 15
        }
        //name
        Item {
            id: namemusic
            width: 405
            height: 51
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 232

            Text {
                id: name
                text: musicController.currentTitle
                width: parent.width
                height: 24
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                font.pointSize: 20
                color: Theme.text_color
            }

            Text {
                id: nameartist
                text: musicController.currentArtist
                width: parent.width
                height: 19
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                anchors.bottom: parent.bottom
                font.pointSize: 16
                color: "#8A94A6" // light #6B7280

            }
        }

        //progress
        Item {
            id: progress

            width: 405
            height: 16

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: namemusic.bottom
            anchors.topMargin: 28

            // 0.0 -> 1.0, driven by the real playback position
            readonly property real ratio: musicController.duration > 0
                                          ? Math.min(1, musicController.position / musicController.duration)
                                          : 0

            // while the finger is on the bar we show the drag position instead
            property bool dragging: false
            property real dragRatio: 0
            readonly property real shownRatio: dragging ? dragRatio : ratio

            Text {
                id: timestart

                text: musicpage.fmt(progress.dragging
                                    ? progress.dragRatio * musicController.duration
                                    : musicController.position)

                width: 44
                height: parent.height

                font.pixelSize: 13
                color: Theme.musicCardTime
            }

            Item {
                id: progressBar

                width: 285
                height: 8

                anchors.centerIn: parent

                clip: true

                // Thanh nền
                Rectangle {
                    anchors.fill: parent

                    radius: height / 2

                    color: Theme.musicProgressTrack
                }

                // Thanh đã chạy
                Rectangle {
                    id: progressFill

                    width: progressBar.width * progress.shownRatio
                    height: progressBar.height

                    radius: height / 2

                    color: Theme.musicProgressFill
                }
            }

            // Seek area: taller than the bar so it is easy to hit with a finger
            MouseArea {
                anchors.centerIn: progressBar
                width: progressBar.width
                height: 44
                enabled: musicController.duration > 0

                function ratioAt(x) {
                    return Math.max(0, Math.min(1, x / width))
                }

                onPressed: function(mouse) {
                    progress.dragRatio = ratioAt(mouse.x)
                    progress.dragging = true
                }
                onPositionChanged: function(mouse) {
                    if (pressed)
                        progress.dragRatio = ratioAt(mouse.x)
                }
                onReleased: function(mouse) {
                    musicController.seek(Math.round(ratioAt(mouse.x) * musicController.duration))
                    progress.dragging = false
                }
                onCanceled: progress.dragging = false
            }

            Text {
                id: timetotal

                text: musicpage.fmt(musicController.duration)

                width: 44
                height: parent.height
                horizontalAlignment: Text.AlignRight

                font.pixelSize: 13
                color: Theme.musicCardTime

                anchors.right: parent.right
            }
        }

        //audio control
        Item {
            id: audiocontrol
            width: 405
            height: 80
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: progress.bottom
            anchors.topMargin: 28

            //back
            Rectangle{
                id: back
                width: 64
                height: 64
                radius: 32
                color: Theme.buttonmusic
                border.width: 1
                border.color: Theme.strokemusic
                anchors.right: playpause.left
                anchors.top: parent.top
                anchors.rightMargin: 24
                anchors.topMargin: 8

                Image {
                    id: iconback
                    source: "../assets/images/music_icon/back_icon.svg"
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                    visible: false
                }
                ColorOverlay {
                        anchors.fill: iconback

                        source: iconback

                        color: Theme.text_color

                        antialiasing: true
                    }

                MouseArea {
                    anchors.fill: parent
                    enabled: musicController.hasMusic
                    onClicked: musicController.previous()
                }
            }

            //play-pause
            Rectangle{
                id: playpause
                width: 80
                height: 80
                radius: 40
                color: "#2F80ED"
                anchors.centerIn: parent

                Image {
                    id: iconplaypause
                    source: musicController.playing
                            ? "../assets/images/music_icon/pause.svg"
                            : "../assets/images/music_icon/play.svg"
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: musicController.hasMusic
                    onClicked: musicController.togglePlay()
                }
            }
            DropShadow {
                    anchors.fill: playpause

                    source: playpause

                    horizontalOffset: 0
                    verticalOffset: 4

                    radius: 12
                    samples: 25

                    color: "#2F80ED"

                    transparentBorder: true
                }


            //next
            Rectangle{
                id: forward
                width: 64
                height: 64
                radius: 32
                color: Theme.buttonmusic
                border.width: 1
                border.color: Theme.strokemusic
                anchors.left: playpause.right
                anchors.top: parent.top
                anchors.leftMargin: 24
                anchors.topMargin: 8

                Image {
                    id: iconnext
                    source: "../assets/images/music_icon/forward_icon.svg"
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                    visible: false
                }
                ColorOverlay {
                        anchors.fill: iconnext

                        source: iconnext

                        color: Theme.text_color

                        antialiasing: true
                    }

                MouseArea {
                    anchors.fill: parent
                    enabled: musicController.hasMusic
                    onClicked: musicController.next()
                }
            }
        }

        //extra options

        Item {
            id: extraoptions
            width: 320
            height: 52
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: audiocontrol.bottom
            anchors.topMargin: 28

            Row {
                id: controlRow

                spacing: 16

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter

                Item {
                    width: 52
                    height: 52

                    Rectangle{
                        anchors.fill: parent
                        radius: 26
                        color: Theme.buttonmusic
                        border.width: 1
                        border.color: Theme.strokemusic
                    }
                    Image {
                        id: imageshuffle
                        source: "../assets/images/music_icon/shuffle_icon.svg"
                        fillMode: Image.PreserveAspectFit
                        anchors.centerIn: parent
                        visible: false
                    }
                    ColorOverlay {
                            anchors.fill: imageshuffle

                            source: imageshuffle

                            color: Theme.text_color

                            antialiasing: true
                        }

                }

                Item {
                    width: 52
                    height: 52

                    Rectangle{
                        anchors.fill: parent
                        radius: 26
                        color: Theme.buttonmusic
                        border.width: 1
                        border.color: Theme.strokemusic
                    }
                    Image {
                        id: imageheart
                        source: "../assets/images/music_icon/heart_icon.svg"
                        fillMode: Image.PreserveAspectFit
                        anchors.centerIn: parent
                        visible: false
                    }
                    ColorOverlay {
                            anchors.fill: imageheart

                            source: imageheart

                            color: Theme.text_color

                            antialiasing: true
                        }
                }

                Item {
                    width: 52
                    height: 52

                    Rectangle{
                        anchors.fill: parent
                        radius: 26
                        color: Theme.buttonmusic
                        border.width: 1
                        border.color: Theme.strokemusic
                    }
                    Image {
                        id: imagemore
                        source: "../assets/images/music_icon/more_icon.svg"
                        fillMode: Image.PreserveAspectFit
                        anchors.centerIn: parent
                        visible: false
                    }
                    ColorOverlay {
                            anchors.fill: imagemore

                            source: imagemore

                            color: Theme.text_color

                            antialiasing: true
                        }
                }

                Item {
                    width: 52
                    height: 52

                    Rectangle{
                        anchors.fill: parent
                        radius: 26
                        color: Theme.buttonmusic
                        border.width: 1
                        border.color: Theme.strokemusic
                    }
                    Image {
                        id: imagevector
                        source: "../assets/images/music_icon/Vector_icon.svg"
                        fillMode: Image.PreserveAspectFit
                        anchors.centerIn: parent
                        visible: false
                    }
                    ColorOverlay {
                            anchors.fill: imagevector

                            source: imagevector

                            color: Theme.text_color

                            antialiasing: true
                        }
                }
            }
        }

        // Volume control
        Item {
            id: volumeControl
            width: 340
            height: 32
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: extraoptions.bottom
            anchors.topMargin: 12

            Image {
                id: volumeLeftIcon
                width: 20
                height: 20
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                source: "../assets/images/setting_icon/volumn_left_icon.svg"
                fillMode: Image.PreserveAspectFit
            }

            Rectangle {
                id: volumeTrack
                width: 285
                height: 6
                radius: 3

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter

                color: Theme.musicProgressTrack

                Rectangle {
                    width: parent.width * musicController.volume
                    height: parent.height
                    radius: 3
                    color: Theme.musicProgressFill
                }
            }

            Image {
                id: volumeRightIcon
                width: 20
                height: 20
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                source: "../assets/images/setting_icon/volumn_right_icon.svg"
                fillMode: Image.PreserveAspectFit
            }

            MouseArea {
                anchors.fill: parent

                function setFrom(x) {
                    // Chỉ tính phần nằm trên volumeTrack
                    var trackX = x - volumeTrack.x
                    musicController.volume =
                            Math.max(0, Math.min(1, trackX / volumeTrack.width))
                }

                onPressed: function(mouse) {
                    setFrom(mouse.x)
                }

                onPositionChanged: function(mouse) {
                    if (pressed)
                        setFrom(mouse.x)
                }
            }
        }

    }

    //playlist
    Item {
        id: playlist
        width: 368
        height: 570
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 11

        Rectangle{
            anchors.fill: parent
            color: Theme.backgroundmusic
            border.width: 1
            border.color: Theme.strokemusic
            radius: 32
        }

        Text {
            id: queue
            text: qsTr("Play list")
            width: 80
            height: 24
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: 32
            anchors.topMargin: 32
            font.pixelSize: 20
            color: Theme.text_color
        }

        Text {
            anchors.centerIn: parent
            visible: !musicController.hasMusic
            text: qsTr("No music found")
            font.pixelSize: 18
            color: "#8A94A6"
        }

        ListView {
            id: musicList

            width: 304
            height: 428

            anchors.top: queue.bottom
            anchors.topMargin: 24
            anchors.horizontalCenter: parent.horizontalCenter

            spacing: 12

            clip: true

            model: musicController.tracks

            delegate: MusicCard {
                width: musicList.width
                height: 76

                musicImage: "../assets/images/music_icon/music_icon.png"
                musicName: modelData.title
                artistName: modelData.artist
                // duration is only known for the loaded track
                musicTime: index === musicController.currentIndex
                           ? musicpage.fmt(musicController.duration) : ""

                selected: musicController.currentIndex === index

                MouseArea {
                    anchors.fill: parent

                    onClicked: musicController.playIndex(index)
                }
            }
        }
    }
}
