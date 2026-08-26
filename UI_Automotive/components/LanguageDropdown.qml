import QtQuick 2.12
import QtGraphicalEffects 1.12
import theme 1.0

Item {
    id: languageDropdown

    // =========================================================
    // PROPERTIES
    // =========================================================

    property string selectedLanguage:
        languageManager.currentLanguage === "vi"
            ? "Vietnamese"
            : "English (US)"

    property bool isOpen: false

    width: 213

    // Header: 44
    // 2 language: 2 * 44
    // Bottom padding: 8
    height: isOpen
            ? 44 + languageRepeater.count * 44 + 8
            : 44

    // =========================================================
    // ANIMATION
    // =========================================================

    Behavior on height {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    // =========================================================
    // BACKGROUND
    // =========================================================

    Rectangle {
        id: dropdownBg

        anchors.fill: parent

        color: Theme.card_status_background

        border.width: 1
        border.color: Theme.card_status_stroke

        radius: 12

        clip: true

        // =====================================================
        // HEADER
        // =====================================================

        Item {
            id: header

            width: parent.width
            height: 44

            // -------------------------------------------------
            // GLOBE ICON
            // -------------------------------------------------

            Image {
                id: globeIcon

                source: "../assets/images/setting_icon/network_icon.svg"

                width: 20
                height: 20

                fillMode: Image.PreserveAspectFit

                visible: false

                anchors.left: parent.left
                anchors.leftMargin: 16

                anchors.verticalCenter: parent.verticalCenter
            }

            ColorOverlay {
                anchors.fill: globeIcon

                source: globeIcon

                color: Theme.text_color
            }

            // -------------------------------------------------
            // SELECTED LANGUAGE
            // -------------------------------------------------

            Text {
                id: selectedLanguageText

                text: languageDropdown.selectedLanguage

                color: Theme.text_color

                font.pixelSize: 14

                anchors.left: globeIcon.right
                anchors.leftMargin: 10

                anchors.verticalCenter: parent.verticalCenter
            }

            // -------------------------------------------------
            // CARET
            // -------------------------------------------------

            Image {
                id: caretIcon

                source: "../assets/images/setting_icon/caret-down.svg"

                width: 16
                height: 16

                fillMode: Image.PreserveAspectFit

                anchors.right: parent.right
                anchors.rightMargin: 16

                anchors.verticalCenter: parent.verticalCenter

                transform: Rotation {
                    origin.x: caretIcon.width / 2
                    origin.y: caretIcon.height / 2

                    angle: languageDropdown.isOpen ? 180 : 0

                    Behavior on angle {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            // -------------------------------------------------
            // HEADER CLICK
            // -------------------------------------------------

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    languageDropdown.isOpen =
                            !languageDropdown.isOpen
                }
            }
        }

        // =====================================================
        // DIVIDER
        // =====================================================

        Rectangle {
            id: divider

            width: parent.width - 24
            height: 1

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: header.bottom

            color: Theme.card_status_stroke

            opacity: languageDropdown.isOpen ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }
            }
        }

        // =====================================================
        // LANGUAGE LIST
        // =====================================================

        Column {
            id: languageList

            width: parent.width

            anchors.top: divider.bottom
            anchors.topMargin: 4

            opacity: languageDropdown.isOpen ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }
            }

            // =================================================
            // LANGUAGE REPEATER
            // =================================================

            Repeater {
                id: languageRepeater

                model: [
                    {
                        code: "en",
                        label: "English (US)",
                        flag: "🇺🇸"
                    },
                    {
                        code: "vi",
                        label: "Vietnamese",
                        flag: "🇻🇳"
                    }
                ]

                delegate: Item {
                    id: languageItem

                    width: languageList.width
                    height: 44

                    // -----------------------------------------
                    // HIGHLIGHT
                    // -----------------------------------------

                    Rectangle {
                        id: highlight

                        anchors.fill: parent

                        anchors.leftMargin: 4
                        anchors.rightMargin: 4

                        radius: 8

                        color:
                            languageDropdown.selectedLanguage
                            === modelData.label
                            ? "#2F80ED22"
                            : hoverArea.containsMouse
                              ? "#FFFFFF0A"
                              : "transparent"
                    }

                    // -----------------------------------------
                    // FLAG
                    // -----------------------------------------

                    Text {
                        id: flagText

                        text: modelData.flag

                        font.pixelSize: 18

                        anchors.left: parent.left
                        anchors.leftMargin: 16

                        anchors.verticalCenter:
                            parent.verticalCenter
                    }

                    // -----------------------------------------
                    // LANGUAGE NAME
                    // -----------------------------------------

                    Text {
                        id: languageLabel

                        text: modelData.label

                        color:
                            languageDropdown.selectedLanguage
                            === modelData.label
                            ? "#2F80ED"
                            : Theme.text_color

                        font.pixelSize: 14

                        font.bold:
                            languageDropdown.selectedLanguage
                            === modelData.label

                        anchors.left: flagText.right
                        anchors.leftMargin: 10

                        anchors.verticalCenter:
                            parent.verticalCenter
                    }

                    // -----------------------------------------
                    // CHECKMARK
                    // -----------------------------------------

                    Text {
                        id: checkmark

                        text: "✓"

                        color: "#2F80ED"

                        font.pixelSize: 14

                        visible:
                            languageDropdown.selectedLanguage
                            === modelData.label

                        anchors.right: parent.right
                        anchors.rightMargin: 16

                        anchors.verticalCenter:
                            parent.verticalCenter
                    }

                    // -----------------------------------------
                    // CLICK
                    // -----------------------------------------

                    MouseArea {
                        id: hoverArea

                        anchors.fill: parent

                        hoverEnabled: true

                        onClicked: {
                            languageManager.setLanguage(modelData.code)

                            languageDropdown.isOpen = false

                            console.log(
                                "Language selected:",
                                modelData.code,
                                modelData.label
                            )
                        }
                    }
                }
            }

            // =================================================
            // BOTTOM PADDING
            // =================================================

            Item {
                width: 1
                height: 4
            }
        }
    }

    // =========================================================
    // DROP SHADOW
    // =========================================================

    layer.enabled: languageDropdown.isOpen

    layer.effect: DropShadow {
        transparentBorder: true

        horizontalOffset: 0
        verticalOffset: 8

        radius: 20
        samples: 21

        color: "#40000000"
    }

    // =========================================================
    // DEBUG
    // =========================================================

    onIsOpenChanged: {
        console.log(
            "LanguageDropdown:",
            "isOpen =", isOpen,
            "height =", height,
            "count =", languageRepeater.count
        )
    }
}
