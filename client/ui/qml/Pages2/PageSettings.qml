import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import PageEnum 1.0
import Style 1.0

import "../Components"
import "../Controls2"
import "../Controls2/TextTypes"
import "../Config"

PageType {
    id: root

    Connections {
        target: ApiNewsController
        function onFetchNewsFinished() {
            PageController.showBusyIndicator(false)
        }
        
        function onErrorOccurred(errorCode, showError) {
            if (showError) {
                PageController.showErrorMessage(errorCode)
                PageController.closePage()
                PageController.showBusyIndicator(false)
            }
        }
    }

    FlickableType {
        anchors.top: parent.top

        contentHeight: content.implicitHeight + content.y + 24

        ColumnLayout {
            id: content

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            y: 24 + PageController.safeAreaTopMargin

            spacing: 16

            RowLayout {
                Layout.fillWidth: true

                H2TextType {
                    Layout.fillWidth: true

                    text: qsTr("Settings")
                    font.pixelSize: 28
                    font.weight: 600
                }

                VexelLogo {
                    Layout.preferredWidth: 76
                    Layout.preferredHeight: 26
                }
            }

            SettingsLanguageCard {
                Layout.fillWidth: true
            }

            GridLayout {
                Layout.fillWidth: true

                columns: width >= 292 ? 2 : 1
                uniformCellWidths: true
                columnSpacing: 10
                rowSpacing: 10

                SettingsTile {
                    Layout.fillWidth: true

                    text: qsTr("Servers")
                    icon.source: "qrc:/images/controls/server.svg"

                    onClicked: PageController.goToPage(PageEnum.PageSettingsServersList)
                }

                SettingsTile {
                    Layout.fillWidth: true

                    text: qsTr("Connection")
                    icon.source: "qrc:/images/controls/radio.svg"

                    onClicked: PageController.goToPage(PageEnum.PageSettingsConnection)
                }

                SettingsTile {
                    Layout.fillWidth: true

                    text: qsTr("Application")
                    icon.source: "qrc:/images/controls/app.svg"

                    onClicked: PageController.goToPage(PageEnum.PageSettingsApplication)
                }

                SettingsTile {
                    Layout.fillWidth: true

                    text: qsTr("Backup")
                    icon.source: "qrc:/images/controls/save.svg"

                    onClicked: PageController.goToPage(PageEnum.PageSettingsBackup)
                }

                SettingsTile {
                    Layout.fillWidth: true

                    text: qsTr("About Vexel")
                    icon.source: "qrc:/images/controls/info.svg"

                    onClicked: PageController.goToPage(PageEnum.PageSettingsAbout)
                }

                SettingsTile {
                    Layout.fillWidth: true

                    visible: ServersUiController.hasServersFromGatewayApi

                    text: qsTr("News & Notifications")
                    icon.source: "qrc:/images/controls/news.svg"
                    showBadge: NewsModel.hasUnread && SettingsController.isNewsNotificationsEnabled()

                    onClicked: {
                        PageController.showBusyIndicator(true)
                        ApiNewsController.fetchNews(true)
                        PageController.goToPage(PageEnum.PageSettingsNewsNotifications)
                    }
                }

                SettingsTile {
                    Layout.fillWidth: true

                    visible: SettingsController.isDevModeEnabled

                    text: qsTr("Dev console")
                    icon.source: "qrc:/images/controls/bug.svg"

                    onClicked: PageController.goToPage(PageEnum.PageDevMenu)
                }
            }

            LinkButtonType {
                Layout.alignment: Qt.AlignHCenter

                visible: GC.isDesktop()
                text: qsTr("Close application")
                leftImageSource: "qrc:/images/controls/x-circle.svg"
                colored: false
                verticalPadding: 8

                onClicked: PageController.closeApplication()
            }
        }
    }
}
