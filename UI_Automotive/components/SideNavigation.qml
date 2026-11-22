import QtQuick
import Qt5Compat.GraphicalEffects
import theme 1.0

Item {
    id: root

    property int languageRevision: 0
    Connections {
        target: languageManager

        function onLanguageChanged() {
            languageRevision++
        }
    }

    property string color_text: "#FFFFFF"

    // Page hiện tại
    property string currentPage: "home"

    // Signal gửi page lên Main.qml
    signal pageSelected(string page)

    width: 96
    height: 600

    // kích thước 1 nút
    readonly property int itemWidth: 68
    readonly property int itemHeight: 87
    readonly property int itemSpacing: 20

    // Danh sách nút: thêm/bớt page chỉ cần sửa ở đây
    readonly property var navItems: [
        { page: "home",       label: QT_TR_NOOP("Home"),       icon: "../assets/images/home_icon.svg" },
        { page: "music",      label: QT_TR_NOOP("Music"),      icon: "../assets/images/music_icon.svg" },
        { page: "navigation", label: QT_TR_NOOP("Navigation"), icon: "../assets/images/navigation_icon.svg" },
        { page: "ai",         label: QT_TR_NOOP("AI"),         icon: "../assets/images/bot.svg" },
        { page: "settings",   label: QT_TR_NOOP("Settings"),   icon: "../assets/images/setting_icon.svg" }
    ]

    readonly property int currentIndex: {
        for (var i = 0; i < navItems.length; ++i) {
            if (navItems[i].page === currentPage)
                return i
        }
        return -1
    }

    // =========================================================
    // BACKGROUND
    // =========================================================
    Rectangle {
        anchors.fill: parent
        color: Theme.navBackground
    }

    // đường kẻ mảnh ngăn với nội dung
    Rectangle {
        width: 1
        height: parent.height
        anchors.right: parent.right
        color: Theme.cardBorder
    }

    // =========================================================
    // NAVIGATION CONTAINER
    // =========================================================
    Item {
        id: nav

        width: root.itemWidth
        height: navColumn.height

        anchors.centerIn: parent

        // ---------- Highlight trượt theo page đang chọn ----------
        Item {
            id: highlight

            width: root.itemWidth
            height: root.itemHeight
            visible: root.currentIndex >= 0

            y: Math.max(0, root.currentIndex) * (root.itemHeight + root.itemSpacing)

            Behavior on y {
                NumberAnimation {
                    duration: 260
                    easing.type: Easing.OutCubic
                }
            }

            RectangularGlow {
                anchors.fill: parent
                glowRadius: 12
                spread: 0.1
                color: Theme.mpAccent
                opacity: Theme.isDark ? 0.45 : 0.3
                cornerRadius: 16 + glowRadius
            }

            Rectangle {
                anchors.fill: parent
                radius: 16
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.35)

                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#4FA3FF" }
                    GradientStop { position: 1.0; color: "#1F63E8" }
                }
            }
        }

        // ---------- Các nút ----------
        Column {
            id: navColumn
            spacing: root.itemSpacing

            Repeater {
                model: root.navItems

                Item {
                    id: btn

                    readonly property bool selected: root.currentPage === modelData.page

                    width: root.itemWidth
                    height: root.itemHeight

                    scale: ma.pressed ? 0.95 : 1.0
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    // phản hồi khi bấm vào nút chưa chọn
                    Rectangle {
                        anchors.fill: parent
                        radius: 16
                        color: Theme.mpGlassFill
                        visible: !btn.selected && ma.pressed
                    }

                    Item {
                        width: 40
                        height: 40

                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 14

                        Image {
                            id: icon

                            anchors.fill: parent
                            source: modelData.icon
                            sourceSize: Qt.size(80, 80)
                            fillMode: Image.PreserveAspectFit

                            visible: false
                        }

                        ColorOverlay {
                            anchors.fill: icon
                            source: icon

                            color: btn.selected ? Theme.navIconSelected : Theme.navIcon

                            Behavior on color { ColorAnimation { duration: 200 } }
                        }
                    }

                    Text {
                        text: {
                            root.languageRevision
                            return qsTr(modelData.label)
                        }

                        color: btn.selected
                               ? Theme.navTextSelected
                               : Theme.navTextUnselected

                        font.pixelSize: 11
                        font.weight: btn.selected ? Font.DemiBold : Font.Normal

                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 9
                    }

                    MouseArea {
                        id: ma
                        anchors.fill: parent

                        onClicked: {
                            root.currentPage = modelData.page
                            root.pageSelected(modelData.page)
                        }
                    }
                }
            }
        }
    }
}
