import QtQuick
import theme 1.0
import "../components"
import Qt5Compat.GraphicalEffects

Item {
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

    // =========================================================
    // NÚT TRÒN KIỂU "GLASS" DÙNG LẠI NHIỀU CHỖ
    // (inline component không thấy id bên ngoài nên màu để cứng bên trong)
    // =========================================================
    component GlassButton: Item {
        id: gb

        property url iconSource
        property real iconSize: 22
        signal clicked()

        opacity: enabled ? 1.0 : 0.4
        scale: ma.pressed ? 0.92 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: ma.pressed ? Theme.mpGlassPressed : Theme.mpGlassFill
            border.width: 1
            border.color: Theme.mpGlassStroke
        }

        Image {
            id: ic
            source: gb.iconSource
            width: gb.iconSize
            height: gb.iconSize
            sourceSize: Qt.size(gb.iconSize * 2, gb.iconSize * 2)
            fillMode: Image.PreserveAspectFit
            anchors.centerIn: parent
            visible: false
        }
        ColorOverlay {
            anchors.fill: ic
            source: ic
            color: Theme.mpIcon
            antialiasing: true
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: gb.clicked()
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.mpAiBgTop }
            GradientStop { position: 0.7; color: Theme.background }
        }
    }

    RadialGradient {
        width: 760
        height: 360
        x: musicpage.width / 2 - width / 2
        y: -height / 2
        horizontalRadius: width / 2
        verticalRadius: height / 2

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.18, 0.5, 0.93, Theme.isDark ? 0.28 : 0.18) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // =========================================================
    // MAIN MUSIC CARD
    // =========================================================
    Item {
        id: music
        width: 485
        height: 570
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 32

        Rectangle {
            anchors.fill: parent
            radius: 32
            border.width: 1
            border.color: Theme.mpCardStroke

            gradient: Gradient {
                GradientStop { position: 0.0;  color: Theme.mpCardTop }
                GradientStop { position: 0.55; color: Theme.mpCardMid }
                GradientStop { position: 1.0;  color: Theme.mpCardBottom }
            }
        }

        // ---------------- ALBUM ART ----------------
        Item {
            id: art
            width: 176
            height: 176
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 24

            RectangularGlow {
                anchors.fill: parent
                glowRadius: 22
                spread: 0.1
                color: "#7B5CFF"
                opacity: Theme.isDark ? 0.35 : 0.22
                cornerRadius: 28 + glowRadius
            }

            Image {
                id: artImg
                anchors.fill: parent
                source: "../assets/images/music_icon/album_icon.png"
                fillMode: Image.PreserveAspectCrop
                visible: false
            }
            Rectangle {
                id: artMask
                anchors.fill: parent
                radius: 28
                visible: false
            }
            OpacityMask {
                anchors.fill: parent
                source: artImg
                maskSource: artMask
            }
        }

        // ---------------- TITLE / ARTIST ----------------
        Item {
            id: namemusic
            width: 405
            height: 56
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: art.bottom
            anchors.topMargin: 18

            Text {
                id: name
                text: musicController.currentTitle
                width: parent.width
                height: 30
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                font.pixelSize: 26
                font.weight: Font.DemiBold
                color: Theme.mpTextPrimary
            }

            Text {
                id: nameartist
                text: musicController.currentArtist
                width: parent.width
                height: 22
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                anchors.bottom: parent.bottom
                font.pixelSize: 17
                color: Theme.mpTextSecondary
            }
        }

        // ---------------- PROGRESS ----------------
        Item {
            id: progress

            width: 405
            height: 16

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: namemusic.bottom
            anchors.topMargin: 24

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
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: 13
                color: Theme.mpTextSecondary
            }

            Item {
                id: progressBar
                width: 285
                height: 6
                anchors.centerIn: parent

                // track
                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: Theme.mpTrack
                }

                // fill (gradient xanh)
                Rectangle {
                    id: progressFill
                    width: progressBar.width * progress.shownRatio
                    height: progressBar.height
                    radius: height / 2

                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.mpProgressStart }
                        GradientStop { position: 1.0; color: Theme.mpAccentLight }
                    }
                }

                // dot phát sáng
                Item {
                    width: 16
                    height: 16
                    x: progressBar.width * progress.shownRatio - width / 2
                    anchors.verticalCenter: parent.verticalCenter

                    RectangularGlow {
                        anchors.fill: parent
                        glowRadius: 8
                        spread: 0.3
                        color: Theme.mpAccent
                        opacity: 0.85
                        cornerRadius: 8 + glowRadius
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: "#FFFFFF"
                        border.width: Theme.isDark ? 0 : 2
                        border.color: Theme.mpAccent
                    }
                }
            }

            // Seek area: cao hơn thanh để dễ chạm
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
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: 13
                color: Theme.mpTextSecondary
                anchors.right: parent.right
            }
        }

        // ---------------- AUDIO CONTROL ----------------
        Item {
            id: audiocontrol
            width: 405
            height: 80
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: progress.bottom
            anchors.topMargin: 22

            // back
            GlassButton {
                id: back
                width: 64
                height: 64
                iconSize: 26
                iconSource: "../assets/images/music_icon/back_icon.svg"
                enabled: musicController.hasMusic
                anchors.right: playpause.left
                anchors.rightMargin: 24
                anchors.verticalCenter: playpause.verticalCenter
                onClicked: musicController.previous()
            }

            // glow phía sau nút play
            RectangularGlow {
                anchors.fill: playpause
                glowRadius: 18
                spread: 0.15
                color: Theme.mpAccent
                opacity: Theme.isDark ? 0.55 : 0.4
                cornerRadius: 40 + glowRadius
            }

            // play-pause
            Rectangle {
                id: playpause
                width: 80
                height: 80
                radius: 40
                anchors.centerIn: parent
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.35)

                scale: playMouse.pressed ? 0.95 : 1.0
                Behavior on scale { NumberAnimation { duration: 90 } }

                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#4FA3FF" }
                    GradientStop { position: 1.0; color: "#1F63E8" }
                }

                Image {
                    id: iconplaypause
                    source: musicController.playing
                            ? "../assets/images/music_icon/pause.svg"
                            : "../assets/images/music_icon/play.svg"
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                }

                MouseArea {
                    id: playMouse
                    anchors.fill: parent
                    enabled: musicController.hasMusic
                    onClicked: musicController.togglePlay()
                }
            }

            // next
            GlassButton {
                id: forward
                width: 64
                height: 64
                iconSize: 26
                iconSource: "../assets/images/music_icon/forward_icon.svg"
                enabled: musicController.hasMusic
                anchors.left: playpause.right
                anchors.leftMargin: 24
                anchors.verticalCenter: playpause.verticalCenter
                onClicked: musicController.next()
            }
        }

        // ---------------- EXTRA OPTIONS ----------------
        Item {
            id: extraoptions
            width: 320
            height: 48
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: audiocontrol.bottom
            anchors.topMargin: 20

            Row {
                spacing: 20
                anchors.centerIn: parent

                GlassButton {
                    width: 48; height: 48; iconSize: 20
                    iconSource: "../assets/images/music_icon/shuffle_icon.svg"
                }
                GlassButton {
                    width: 48; height: 48; iconSize: 20
                    iconSource: "../assets/images/music_icon/heart_icon.svg"
                }
                GlassButton {
                    width: 48; height: 48; iconSize: 20
                    iconSource: "../assets/images/music_icon/more_icon.svg"
                }
                GlassButton {
                    width: 48; height: 48; iconSize: 20
                    iconSource: "../assets/images/music_icon/Vector_icon.svg"
                }
            }
        }

        // ---------------- VOLUME ----------------
        Item {
            id: volumeControl
            width: 340
            height: 32
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: extraoptions.bottom
            anchors.topMargin: 18

            Image {
                id: volumeLeftIcon
                width: 20
                height: 20
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                source: "../assets/images/setting_icon/volumn_left_icon.svg"
                sourceSize: Qt.size(40, 40)
                fillMode: Image.PreserveAspectFit
                visible: false
            }
            ColorOverlay {
                anchors.fill: volumeLeftIcon
                source: volumeLeftIcon
                color: Theme.mpTextSecondary
            }

            Rectangle {
                id: volumeTrack
                width: 285
                height: 6
                radius: 3
                anchors.centerIn: parent
                color: Theme.mpTrack

                Rectangle {
                    width: parent.width * musicController.volume
                    height: parent.height
                    radius: 3

                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.mpProgressStart }
                        GradientStop { position: 1.0; color: Theme.mpAccentLight }
                    }
                }

                Item {
                    width: 14
                    height: 14
                    x: volumeTrack.width * musicController.volume - width / 2
                    anchors.verticalCenter: parent.verticalCenter

                    RectangularGlow {
                        anchors.fill: parent
                        glowRadius: 6
                        spread: 0.3
                        color: Theme.mpAccent
                        opacity: 0.8
                        cornerRadius: 7 + glowRadius
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 7
                        color: "#FFFFFF"
                        border.width: Theme.isDark ? 0 : 2
                        border.color: Theme.mpAccent
                    }
                }
            }

            Image {
                id: volumeRightIcon
                width: 20
                height: 20
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                source: "../assets/images/setting_icon/volumn_right_icon.svg"
                sourceSize: Qt.size(40, 40)
                fillMode: Image.PreserveAspectFit
                visible: false
            }
            ColorOverlay {
                anchors.fill: volumeRightIcon
                source: volumeRightIcon
                color: Theme.mpTextSecondary
            }

            MouseArea {
                anchors.fill: parent
                preventStealing: true

                function setFrom(x) {
                    // Chỉ tính phần nằm trên volumeTrack
                    var trackX = x - volumeTrack.x
                    musicController.volume =
                            Math.max(0, Math.min(1, trackX / volumeTrack.width))
                }

                onPressed: function(mouse) { setFrom(mouse.x) }
                onPositionChanged: function(mouse) { if (pressed) setFrom(mouse.x) }
            }
        }
    }

    // =========================================================
    // PLAYLIST
    // =========================================================
    Item {
        id: playlist
        width: 368
        height: 570
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 11

        Rectangle {
            anchors.fill: parent
            radius: 32
            border.width: 1
            border.color: Theme.mpListStroke

            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.mpListTop }
                GradientStop { position: 1.0; color: Theme.mpListBottom }
            }
        }

        // thanh nhấn xanh bên trái tiêu đề
        Rectangle {
            id: headerBar
            width: 4
            height: 28
            radius: 2
            color: Theme.mpAccent
            anchors.left: parent.left
            anchors.leftMargin: 28
            anchors.top: parent.top
            anchors.topMargin: 30
        }

        Text {
            id: queue
            text: qsTr("Play list")
            anchors.left: headerBar.right
            anchors.leftMargin: 12
            anchors.verticalCenter: headerBar.verticalCenter
            font.pixelSize: 22
            font.weight: Font.DemiBold
            color: Theme.mpTextPrimary
        }

        Text {
            text: qsTr("%1 tracks").arg(musicList.count)
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: headerBar.verticalCenter
            font.pixelSize: 14
            color: Theme.mpTextSecondary
            visible: musicController.hasMusic
        }

        Text {
            anchors.centerIn: parent
            visible: !musicController.hasMusic
            text: qsTr("No music found")
            font.pixelSize: 18
            color: Theme.mpTextSecondary
        }

        ListView {
            id: musicList

            anchors.top: headerBar.bottom
            anchors.topMargin: 22
            anchors.left: parent.left
            anchors.leftMargin: 28
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 28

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
                playing: musicController.playing

                MouseArea {
                    anchors.fill: parent
                    onClicked: musicController.playIndex(index)
                }
            }
        }
    }
}
