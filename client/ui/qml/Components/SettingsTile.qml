import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import QtQuick.Layouts

import Style 1.0

import "../Controls2"
import "../Controls2/TextTypes"

AbstractButton {
    id: root

    property bool showBadge: false

    padding: 12
    hoverEnabled: true
    icon.width: 20
    icon.height: 20
    icon.color: AmneziaStyle.color.textAccent

    Accessible.role: Accessible.Button
    Accessible.name: text

    background: Rectangle {
        radius: 16
        color: root.down ? AmneziaStyle.color.bgSheet
                         : root.hovered ? AmneziaStyle.color.bgSurfaceAlt : AmneziaStyle.color.bgSurface
        border.width: 1
        border.color: root.hovered ? AmneziaStyle.color.borderMedium : AmneziaStyle.color.borderFaint

        FocusRingType {
            visible: root.visualFocus
            accent: true
        }
    }

    contentItem: ColumnLayout {
        spacing: 8

        RowLayout {
            Layout.fillWidth: true

            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32

                radius: 10
                color: AmneziaStyle.color.bgAccentSubtle

                IconImage {
                    anchors.centerIn: parent

                    width: root.icon.width
                    height: root.icon.height
                    source: root.icon.source
                    sourceSize: Qt.size(width, height)
                    color: root.icon.color
                }

                DotBadgeType {
                    anchors.right: parent.right
                    anchors.top: parent.top

                    visible: root.showBadge
                    color: AmneziaStyle.color.accentLight
                }
            }

            Item {
                Layout.fillWidth: true
            }

            IconImage {
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16

                source: "qrc:/images/controls/chevron-right.svg"
                sourceSize: Qt.size(16, 16)
                color: AmneziaStyle.color.iconSecondary
            }
        }

        SmallTextType {
            Layout.fillWidth: true
            Layout.minimumHeight: 36

            text: root.text
            color: AmneziaStyle.color.textPrimary
            font.weight: 500
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    Keys.onEnterPressed: root.click()
    Keys.onReturnPressed: root.click()
}
