import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Row {
    id: root
    spacing: 6

    property real ramUsage: 0
    property real displayRamUsage: 0

    Behavior on displayRamUsage {
        NumberAnimation {
            duration: 500
            easing.type: Easing.OutCubic
        }
    }

    onRamUsageChanged: displayRamUsage = ramUsage

    Process {
        id: ramProc
        command: ["sh", "-c", "free | grep Mem"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                if (!data)
                    return;
                const p = data.trim().split(/\s+/);
                const total = parseInt(p[1]);
                const available = parseInt(p[6]);
                ramUsage = (total - available) / total;
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: ramProc.running = true
    }

    CircularProgress {
        anchors.verticalCenter: parent.verticalCenter
        progress: root.displayRamUsage
        ringWidth: 2.5
        progressColor: "#8c977d"

        MaterialIcon {
            anchors.centerIn: parent
            icon: "vital_signs"
            iconSize: 14
            iconColor: "#8c977d"
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        font.family: "Google Sans Flex"
        font.pixelSize: 16
        color: "#ebedfb"
        text: Math.round(root.ramUsage * 100)
    }
}
