import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Common

Variants {
    id: notificationRepeater
    model: Quickshell.screens
    property var service

    PanelWindow {
        id: notificationWindow
        property var modelData
        property var notifications: []
        property bool hasNotifications: false

        WlrLayershell.exclusiveZone: -1

        anchors.bottom: true
        implicitWidth: 600
        implicitHeight: modelData.height
        color: "transparent"

        mask: Region {
            item: notificationContainer
        }

        Component.onCompleted: {
            if (notificationRepeater.service) {
                notificationRepeater.service.registerWindow(notificationWindow);
            }
        }

        Component.onDestruction: {
            if (notificationRepeater.service) {
                notificationRepeater.service.unregisterWindow(notificationWindow);
            }
        }

        function createNotification(notification) {
            const notifItem = notificationItemComponent.createObject(notificationColumn, {
                notification: notification
            });

            if (notifItem) {
                notifications.push(notifItem);
                hasNotifications = true;

                notifItem.closed.connect(function () {
                    const idx = notifications.indexOf(notifItem);
                    if (idx > -1) {
                        notifications.splice(idx, 1);
                    }
                    if (notifications.length === 0) {
                        hasNotifications = false;
                    }
                    notifItem.destroy();
                });
            } else {
                console.error("Failed to create notification item");
            }
        }

        // ---------------- Notification Item Component ----------------
        Component {
            id: notificationItemComponent

            Item {
                id: notifItem
                property var notification
                property real progress: 1.0
                property real originalHeight: contentLayout.implicitHeight + 24 + 16
                signal closed

                width: parent.width
                height: originalHeight
                opacity: 1

                Behavior on height {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }

                Component.onCompleted: {
                    dismissTimer.start();
                    progressTimer.start();
                }

                function dismiss() {
                    dismissTimer.stop();
                    progressTimer.stop();
                    progress = 0; // immediately shrink progress bar
                    dismissAnimation.start();
                }

                Timer {
                    id: dismissTimer
                    interval: 5000
                    onTriggered: dismiss()
                }

                Timer {
                    id: progressTimer
                    interval: 50
                    repeat: true
                    property real startTime: Date.now()
                    onTriggered: {
                        const elapsed = Date.now() - startTime;
                        notifItem.progress = Math.max(0, 1 - (elapsed / 5000));
                    }
                }

                SequentialAnimation {
                    id: dismissAnimation
                    running: false
                    ParallelAnimation {
                        NumberAnimation {
                            target: notifItem
                            property: "opacity"
                            to: 0
                            duration: 250
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: notifItem
                            property: "height"
                            to: 0
                            duration: 250
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: notifRect
                            property: "height"
                            to: 0
                            duration: 250
                            easing.type: Easing.OutCubic
                        }
                    }
                    ScriptAction {
                        script: notifItem.closed()
                    }
                }

                Rectangle {
                    id: notifRect
                    width: parent.width
                    height: notifItem.height
                    color: "#1e1e1e"
                    radius: 12

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: notifItem.dismiss()
                    }

                    ColumnLayout {
                        id: contentLayout
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 40
                                Layout.preferredHeight: 40
                                color: "#313244"
                                radius: 12

                                Image {
                                    anchors.centerIn: parent
                                    width: 32
                                    height: 32
                                    source: notifItem.notification.icon || ""
                                    smooth: true
                                    fillMode: Image.PreserveAspectFit

                                    Rectangle {
                                        anchors.fill: parent
                                        color: "#6c7086"
                                        radius: 12
                                        visible: parent.status !== Image.Ready

                                        Text {
                                            anchors.centerIn: parent
                                            text: notifItem.notification.appName ? notifItem.notification.appName.substring(0, 1).toUpperCase() : "?"
                                            color: "#cdd6f4"
                                            font {
                                                pixelSize: 18
                                                weight: Font.DemiBold
                                                family: "Google Sans Flex"
                                            }
                                        }
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: -4

                                Text {
                                    Layout.fillWidth: true
                                    text: notifItem.notification.summary || "Notification"
                                    color: "#e8e3e3"
                                    font {
                                        pixelSize: 20
                                        weight: Font.DemiBold
                                        family: "Google Sans Flex"
                                    }
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: notifItem.notification.appName || ""
                                    color: "#585858"
                                    font {
                                        pixelSize: 14
                                        family: "Google Sans Flex"
                                    }
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: notifItem.notification.body || ""
                            color: "#e8e3e3"
                            font {
                                pixelSize: 14
                                family: "Google Sans Flex"
                            }
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            visible: text !== ""
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            height: 4
                            color: "#585858"
                            radius: 2

                            Rectangle {
                                anchors.fill: parent
                                width: parent.width * notifItem.progress
                                color: "#e8e3e3"
                                radius: 2

                                Behavior on width {
                                    NumberAnimation {
                                        duration: 250
                                        easing.type: Easing.Linear
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---------------- Notification Container ----------------
        Item {
            id: notificationContainer
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
            }
            width: 450
            height: parent.height

            Rectangle {
                id: containerRect
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: parent.width
                height: notificationColumn.height
                color: "#151515"
                topLeftRadius: 20
                topRightRadius: 20
                clip: true

                Behavior on height {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }

                Column {
                    id: notificationColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    spacing: 8
                }
            }

            RoundCorner {
                corner: RoundCorner.CornerEnum.BottomRight
                anchors.right: containerRect.left
                anchors.bottom: containerRect.bottom
                implicitSize: notificationWindow.hasNotifications ? 20 : 0
                color: "#151515"

                Behavior on implicitSize {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }

            RoundCorner {
                corner: RoundCorner.CornerEnum.BottomLeft
                anchors.left: containerRect.right
                anchors.bottom: containerRect.bottom
                implicitSize: notificationWindow.hasNotifications ? 20 : 0
                color: "#151515"

                Behavior on implicitSize {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
