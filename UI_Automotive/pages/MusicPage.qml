import QtQuick 2.12
import theme 1.0
import "../components"
import QtGraphicalEffects 1.12

Item{
    id: musicpage

    property int currentMusic: -1


    anchors.fill: parent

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
                text: qsTr("Noi Nay Co Anh")
                width: parent.width
                height: 24
                horizontalAlignment: Text.AlignHCenter
                font.pointSize: 20
                color: Theme.text_color
            }

            Text {
                id: nameartist
                text: qsTr("ST MTP")
                width: parent.width
                height: 19
                horizontalAlignment: Text.AlignHCenter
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

            // Giá trị progress: 0.0 -> 1.0
            property real progressValue: 0

            Text {
                id: timestart

                text: "0:00"

                width: 27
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

                    width: progressBar.width * progress.progressValue
                    height: progressBar.height

                    radius: height / 2

                    color: Theme.musicProgressFill
                }
            }

            Text {
                id: timetotal

                text: "5:21"

                width: 27
                height: parent.height

                font.pixelSize: 13
                color: Theme.musicCardTime

                anchors.right: parent.right
            }

            // Tự chạy từ đầu -> cuối
            NumberAnimation {
                id: progressAnimation

                target: progress
                property: "progressValue"

                from: 0
                to: 1

                duration: 321000   // 5:21 = 321 giây

                running: true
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
                    source: "../assets/images/music_icon/pause.svg"
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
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
            text: qsTr("Queue")
            width: 80
            height: 24
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: 32
            anchors.topMargin: 32
            font.pixelSize: 20
            color: Theme.text_color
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

            model: ListModel {
                ListElement {
                    musicImage: "../assets/images/music_icon/music_icon.png"
                    musicName: "Như ngày hôm qua"
                    artistName: "MTP"
                    musicTime: "4:32"
                }

                ListElement {
                    musicImage: "../assets/images/music_icon/music_icon.png"
                    musicName: "Lạc trôi"
                    artistName: "MTP"
                    musicTime: "4:20"
                }

                ListElement {
                    musicImage: "../assets/images/music_icon/music_icon.png"
                    musicName: "Chúng ta của hiện tại"
                    artistName: "MTP"
                    musicTime: "5:01"
                }

                ListElement {
                    musicImage: "../assets/images/music_icon/music_icon.png"
                    musicName: "Hãy trao cho anh"
                    artistName: "MTP"
                    musicTime: "4:10"
                }

                ListElement {
                    musicImage: "../assets/images/music_icon/music_icon.png"
                    musicName: "Có chắc yêu là đây"
                    artistName: "MTP"
                    musicTime: "3:45"
                }

                ListElement {
                    musicImage: "../assets/images/music_icon/music_icon.png"
                    musicName: "Muộn rồi mà sao còn"
                    artistName: "MTP"
                    musicTime: "4:05"
                }

                ListElement {
                    musicImage: "../assets/images/music_icon/music_icon.png"
                    musicName: "Nơi này có anh"
                    artistName: "MTP"
                    musicTime: "4:30"
                }
            }

            delegate: MusicCard {
                width: musicList.width
                height: 76

                musicImage: model.musicImage
                musicName: model.musicName
                artistName: model.artistName
                musicTime: model.musicTime

                selected: musicpage.currentMusic === index

                MouseArea {
                    anchors.fill: parent

                    onClicked: {
                        musicpage.currentMusic = index
                    }
                }
            }
        }
//        Column{
//            anchors.top: queue.bottom
//            anchors.topMargin: 24
//            anchors.horizontalCenter: parent.horizontalCenter
//            spacing: 12

//            MusicCard {
//                musicImage: "../assets/images/music_icon/music_icon.png"
//                musicName: "Như ngày hôm qua"
//                artistName: "MTP"
//                musicTime: "4:32"

//                selected: currentMusic === 0

//                MouseArea {
//                    anchors.fill: parent

//                    onClicked: currentMusic = 0
//                }
//            }
//            MusicCard {
//                musicImage: "../assets/images/music_icon/music_icon.png"
//                musicName: "Như ngày hôm qua"
//                artistName: "MTP"
//                musicTime: "4:32"

//                selected: currentMusic === 0

//                MouseArea {
//                    anchors.fill: parent

//                    onClicked: currentMusic = 0
//                }
//            }
//            MusicCard {
//                musicImage: "../assets/images/music_icon/music_icon.png"
//                musicName: "Như ngày hôm qua"
//                artistName: "MTP"
//                musicTime: "4:32"

//                selected: currentMusic === 0

//                MouseArea {
//                    anchors.fill: parent

//                    onClicked: currentMusic = 0
//                }
//            }
//            MusicCard {
//                musicImage: "../assets/images/music_icon/music_icon.png"
//                musicName: "Như ngày hôm qua"
//                artistName: "MTP"
//                musicTime: "4:32"

//                selected: currentMusic === 0

//                MouseArea {
//                    anchors.fill: parent

//                    onClicked: currentMusic = 0
//                }
//            }
//            MusicCard {
//                musicImage: "../assets/images/music_icon/music_icon.png"
//                musicName: "Như ngày hôm qua"
//                artistName: "MTP"
//                musicTime: "4:32"

//                selected: currentMusic === 0

//                MouseArea {
//                    anchors.fill: parent

//                    onClicked: currentMusic = 0
//                }
//            }
//        }
    }
}
