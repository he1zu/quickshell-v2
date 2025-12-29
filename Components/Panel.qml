import QtQuick
import Quickshell
import qs.Common
import qs.Widgets.Panel

Scope {
    PanelWindow {
        id: panel
        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: 40
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: "#151515"

            RoundCorner {
                id: topLeftCorner
                color: "black"
                anchors.top: parent.top
                anchors.left: parent.left
                implicitSize: 15
            }

            RoundCorner {
                id: topRightCorner
                color: "black"
                anchors.top: parent.top
                anchors.right: parent.right
                implicitSize: 15
                corner: RoundCorner.CornerEnum.TopRight
            }

            Window {
              anchors.left: parent.left
              anchors.leftMargin: 20
            }
            Row {
                anchors.right: workspacesContainer.left
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                PanelContainer {
                    Cpu {}
                    Ram {}
                    Media {}
                }
            }

            // Center item - absolutely centered
            PanelContainer {
                id: workspacesContainer
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                Workspaces {}
            }

            // Right side items - anchored to center of workspaces
            Row {
                anchors.left: workspacesContainer.right
                anchors.leftMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                PanelContainer {
                    Time {
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Row {
                      spacing: -4
                      ScreenshotButton {
                          anchors.verticalCenter: parent.verticalCenter
                      }
                      VolumeButton {
                          anchors.verticalCenter: parent.verticalCenter
                      }
                      BrightnessButton {
                          anchors.verticalCenter: parent.verticalCenter
                      }
                    }
                    Battery {
                        anchors.verticalCenter: parent.verticalCenter
                    }

                }
            }

            Row {
              anchors.right: parent.right
              anchors.rightMargin: 20
              anchors.verticalCenter: parent.verticalCenter
              spacing: -4 

              WifiButton {}
              BluetoothButton {}
              PowerButton {}
            }
        }
    }

    PanelWindow {
        id: rightBottomCorner
        anchors.top: true
        anchors.right: true
        implicitWidth: 35
        implicitHeight: 35
        color: "transparent"

        RoundCorner {
            color: "#151515"
            anchors.fill: parent
            corner: RoundCorner.CornerEnum.TopRight
        }
    }

    PanelWindow {
        id: leftBottomCorner
        anchors.top: true
        anchors.left: true
        implicitWidth: 35
        implicitHeight: 35
        color: "transparent"

        RoundCorner {
            color: "#151515"
            anchors.fill: parent
        }
    }
}
