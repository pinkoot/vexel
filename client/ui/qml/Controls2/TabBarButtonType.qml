import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import QtQuick.Layouts

import "TextTypes"

import Style 1.0

TabButton {
    id: root

    property bool showBadge: false

    implicitWidth: 92
    implicitHeight: 62
    width: implicitWidth
    height: implicitHeight

    hoverEnabled: true

    padding: 0

    icon.width: 24
    icon.height: 24
    icon.color: root.checked ? AmneziaStyle.color.accentLight : AmneziaStyle.color.iconDefault

    Accessible.name: root.text

    background: Item {
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: 42
            height: 3
            radius: height / 2
            color: AmneziaStyle.color.accentLight
            visible: root.checked
        }

        FocusRingType {
            radius: 12
            visible: root.visualFocus
        }
    }

    contentItem: ColumnLayout {
        spacing: 2

        IconImage {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 4
            Layout.preferredWidth: root.icon.width
            Layout.preferredHeight: root.icon.height

            source: root.icon.source
            sourceSize: Qt.size(root.icon.width, root.icon.height)
            color: root.icon.color

            DotBadgeType {
                anchors.horizontalCenter: parent.left
                anchors.horizontalCenterOffset: 20.5
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: 3.5

                visible: root.showBadge
                color: AmneziaStyle.color.accentLight
            }
        }
        SmallTextType {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 5
            text: root.text
            color: root.checked ? AmneziaStyle.color.accentLight : AmneziaStyle.color.textSecondary
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    Keys.onEnterPressed: {
        root.checked = true
        root.clicked()
    }
    Keys.onReturnPressed: {
        root.checked = true
        root.clicked()
    }
}
