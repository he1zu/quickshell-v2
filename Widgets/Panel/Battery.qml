import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Widgets
import Qt5Compat.GraphicalEffects
import qs.Common

Item {
    id: root
    implicitWidth: 40
    implicitHeight: 25

    //readonly property real percentage: UPower.displayDevice?.percentage ?? 1
    readonly property real percentage: 1
    readonly property bool isCharging: UPower.displayDevice?.state === UPowerDeviceState.Charging

    property real pct: percentage * 100
    property string pctText: Math.floor(pct)

    property int notifiedLevel: -1

    property color batteryColor: {
        if (pct < 20)
            return "#b66467";
        return "#8c977d";
    }

    property string icon: isCharging ? "bolt" : ""

    Connections {
        target: UPower.displayDevice

        function onPercentageChanged() {
            if (isCharging) {
                notifiedLevel = -1;
                return;
            }

            const p = Math.floor(pct);
            if (p === notifiedLevel)
                return;

            if (p <= 5 && notifiedLevel > 5) {
                notifiedLevel = 5;
                notify("Battery critically low", "Please plug in your charger immediately to avoid shutdown!");
            } else if (p <= 20 && notifiedLevel > 20) {
                notifiedLevel = 20;
                notify("Low battery", "Please plug in your charger soon!");
            }
        }

        function notify(title, body) {
            Quickshell.execDetached({
                command: ["notify-send", title, body]
            });
        }
    }

    function clampPercent(x) {
        return Math.max(0, Math.min(100, x)) / 100;
    }

    function opacify(color, opacity) {
        return Qt.rgba(color.r, color.g, color.b, opacity);
    }

    Component {
        id: batteryDisplay

        Row {
            anchors.centerIn: parent
            spacing: -2

            MaterialIcon {
                visible: root.icon !== ""
                icon: "bolt"
                iconSize: 12
                color: labelColor
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: root.pctText
                font {
                    pixelSize: 16
                    family: "Google Sans Flex"
                    weight: Font.DemiBold
                }
                color: labelColor
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    ClippingRectangle {
        id: background
        anchors.fill: parent
        radius: 15
        color: opacify(root.batteryColor, 0.2)

        Loader {
            x: (root.width - width) / 2
            y: (root.height - height) / 2
            sourceComponent: batteryDisplay
            property color iconColor: root.batteryColor
            property color labelColor: root.batteryColor
        }

        Rectangle {
            id: bar
            clip: true

            width: parent.width * root.clampPercent(root.pct)
            height: parent.height
            color: root.batteryColor

            Behavior on width {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.InOutQuad
                }
            }

            Loader {
                x: (root.width - width) / 2
                y: (root.height - height) / 2
                sourceComponent: batteryDisplay
                property color iconColor: "#151515"
                property color labelColor: "#151515"
            }
        }
    }
}
