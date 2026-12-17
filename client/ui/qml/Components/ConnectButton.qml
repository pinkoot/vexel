import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes

import Style 1.0

import "../Controls2"
import "../Controls2/TextTypes"

Button {
    id: root

    property bool connected: ConnectionController.isConnected
    property bool inProgress: ConnectionController.isConnectionInProgress

    implicitWidth: 238
    implicitHeight: 238

    padding: 0
    hoverEnabled: true

    text: ConnectionController.connectionStateText

    Connections {
        target: ConnectionController

        function onPreparingConfig() {
            PageController.showNotificationMessage(qsTr("Unable to disconnect during configuration preparation"))
        }
    }

    QtObject {
        id: d

        readonly property real ringRadius: (Math.min(root.width, root.height) - 2) / 2
        readonly property color ringColor: root.connected && !root.inProgress ? AmneziaStyle.color.connectRing
                                                                               : AmneziaStyle.color.borderEmphasis
        readonly property int glowMargin: 24
    }

    background: Item {
        implicitWidth: 238
        implicitHeight: 238

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: width / 2
            gradient: Gradient {
                GradientStop { position: 0; color: root.connected ? AmneziaStyle.color.connectSurface : AmneziaStyle.color.bgSurface }
                GradientStop { position: 1; color: AmneziaStyle.color.bgBase }
            }
        }

        Item {
            anchors.fill: parent

            opacity: root.connected ? 0.4 : 0.12

            Item {
                id: diskSource

                anchors.fill: parent
                anchors.margins: -d.glowMargin

                Shape {
                    anchors.fill: parent

                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        fillColor: AmneziaStyle.color.transparent
                        strokeColor: d.ringColor
                        strokeWidth: 1

                        PathAngleArc {
                            centerX: diskSource.width / 2
                            centerY: diskSource.height / 2
                            radiusX: d.ringRadius
                            radiusY: d.ringRadius
                            startAngle: 0
                            sweepAngle: 360
                        }
                    }
                }
            }

            ShadowType {
                anchors.fill: diskSource
                z: -1

                source: diskSource
                color: AmneziaStyle.color.shadowGlow
                blur: 6
            }
        }

        Item {
            anchors.fill: parent

            RingGlowType {
                anchors.fill: parent
                anchors.margins: -d.glowMargin

                color: root.connected || root.inProgress ? AmneziaStyle.color.connectGlow : AmneziaStyle.color.borderMedium
                strokeWidth: 4
                radius: d.ringRadius
                startAngle: 100
                sweepAngle: root.inProgress ? 160 : 360
            }

            Shape {
                id: ringSource

                anchors.fill: parent
                anchors.margins: -d.glowMargin

                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: AmneziaStyle.color.transparent
                    strokeColor: d.ringColor
                    strokeWidth: root.connected ? 3.5 : 2
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: ringSource.width / 2
                        centerY: ringSource.height / 2
                        radiusX: d.ringRadius
                        radiusY: d.ringRadius
                        startAngle: 100
                        sweepAngle: root.inProgress ? 160 : 360
                    }
                }
            }

            RotationAnimator on rotation {
                running: root.inProgress
                from: 0
                to: 360
                loops: Animation.Infinite
                duration: 1000
            }
        }

        FocusRingType {
            radius: root.width / 2
            accent: true
            visible: root.visualFocus
        }
    }

    contentItem: Item {
        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width - 32, 200)
            spacing: 12

            Shape {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 52
                Layout.preferredHeight: 52
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: AmneziaStyle.color.transparent
                    strokeColor: AmneziaStyle.color.textPrimary
                    strokeWidth: 3.5
                    capStyle: ShapePath.RoundCap

                    PathAngleArc { centerX: 26; centerY: 29; radiusX: 20; radiusY: 20; startAngle: -54; sweepAngle: 288 }
                }

                ShapePath {
                    startX: 26
                    startY: 4
                    fillColor: AmneziaStyle.color.transparent
                    strokeColor: AmneziaStyle.color.textPrimary
                    strokeWidth: 3.5
                    capStyle: ShapePath.RoundCap

                    PathLine { x: 26; y: 23 }
                }
            }

            ButtonTextType {
                Layout.fillWidth: true
                text: root.text
                color: AmneziaStyle.color.textPrimary
                lineHeight: 27 + LanguageUiController.getLineHeightAppend()
                font.pixelSize: 19
                font.weight: 700
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    onClicked: {
        ConnectionController.connectButtonClicked()
    }

    Keys.onEnterPressed: root.clicked()
    Keys.onReturnPressed: root.clicked()
}
