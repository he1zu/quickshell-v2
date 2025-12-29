import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

import qs.Widgets.DesktopClock

PanelWindow {
    id: clock
    implicitWidth: 500
    implicitHeight: clock.implicitWidth
    anchors {
        bottom: true
        left: true
    }
    margins {
        bottom: 10
        left: 10
    }
    WlrLayershell.layer: WlrLayer.Background
    color: "transparent"

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            var currentTime = new Date();
            text.text = Qt.formatDateTime(currentTime, "hh:mm");
            date.text = Qt.formatDateTime(currentTime, "ddd, dd/MM");
        }
        Component.onCompleted: triggered()
    }

    Text {
        id: text
        anchors.centerIn: parent
        color: "#e8e3e3"
        font {
            family: "Google Sans Flex"
            pixelSize: 120
            weight: Font.DemiBold
        }
    }

    Text {
        id: date
        anchors {
            right: parent.right
            bottom: parent.bottom
        }
        bottomPadding: 150
        rightPadding: 30
        color: "#e8e3e3"
        font {
            family: "Google Sans Flex"
            pixelSize: 45
            weight: Font.Regular
        }
    }

    // Weather display component
    WeatherDisplay {
        anchors {
            right: parent.right
            top: parent.top
            rightMargin: 25
            topMargin: 150
        }
    }
}
