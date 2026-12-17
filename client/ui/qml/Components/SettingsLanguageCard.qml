import QtQuick
import QtQuick.Controls.impl
import QtQuick.Layouts

import AvailableLanguageEnum 1.0
import Style 1.0

import "../Controls2"
import "../Controls2/TextTypes"

Rectangle {
    id: root

    implicitWidth: content.implicitWidth + 32
    implicitHeight: content.implicitHeight + 28
    radius: 20
    border.width: 1
    border.color: AmneziaStyle.color.borderSoft

    gradient: Gradient {
        GradientStop { position: 0; color: AmneziaStyle.color.connectSurface }
        GradientStop { position: 1; color: AmneziaStyle.color.bgSurface }
    }

    ColumnLayout {
        id: content

        anchors.fill: parent
        anchors.margins: 16
        anchors.topMargin: 14
        anchors.bottomMargin: 14

        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            spacing: 8

            IconImage {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18

                source: "qrc:/images/controls/globe-2.svg"
                sourceSize: Qt.size(18, 18)
                color: AmneziaStyle.color.accentLight
            }

            H3TextType {
                Layout.fillWidth: true

                text: qsTr("Interface language")
            }
        }

        RowLayout {
            Layout.fillWidth: true

            spacing: 8

            SegmentType {
                Layout.fillWidth: true
                size: SegmentType.Medium
                text: "Русский"

                checked: LanguageUiController.currentLanguageIndex === AvailableLanguageEnum.Russian
                onClicked: {
                    if (!checked) {
                        LanguageUiController.changeLanguage(AvailableLanguageEnum.Russian)
                    }
                }
            }

            SegmentType {
                Layout.fillWidth: true
                size: SegmentType.Medium
                text: "English"

                checked: LanguageUiController.currentLanguageIndex === AvailableLanguageEnum.English
                onClicked: {
                    if (!checked) {
                        LanguageUiController.changeLanguage(AvailableLanguageEnum.English)
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            SmallTextType {
                Layout.fillWidth: true

                visible: LanguageUiController.currentLanguageIndex !== AvailableLanguageEnum.Russian
                         && LanguageUiController.currentLanguageIndex !== AvailableLanguageEnum.English
                text: LanguageUiController.currentLanguageName
                elide: Text.ElideRight
            }

            LinkButtonType {
                Layout.alignment: Qt.AlignRight
                Layout.maximumWidth: content.width

                text: qsTr("All languages")
                rightImageSource: "qrc:/images/controls/chevron-right.svg"
                verticalPadding: 4

                onClicked: languagePicker.open()
            }
        }
    }

    SelectLanguageDrawer {
        id: languagePicker
    }
}
