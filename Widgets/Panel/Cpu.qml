import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Row {
    id: root
    spacing: 6

    property real cpuUsage: 0
    property real displayCpuUsage: 0
    property var lastIdle: 0
    property var lastTotal: 0

    Behavior on displayCpuUsage {
        NumberAnimation {
            duration: 500
            easing.type: Easing.OutCubic
        }
    }

    onCpuUsageChanged: displayCpuUsage = cpuUsage

    Process {
        id: cpuProc
        command: ["sh", "-c", "head -1 /proc/stat"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                if (!data)
                    return;
                const p = data.trim().split(/\s+/);
                const idle = parseInt(p[4]) + parseInt(p[5]);
                const total = p.slice(1).reduce((a, b) => a + parseInt(b), 0);

                if (lastTotal > 0) {
                    cpuUsage = 1 - ((idle - lastIdle) / (total - lastTotal));
                }

                lastIdle = idle;
                lastTotal = total;
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: cpuProc.running = true
    }

    CircularProgress {
        anchors.verticalCenter: parent.verticalCenter
        progress: root.displayCpuUsage
        ringWidth: 2.5
        progressColor: "#8c977d"

        MaterialIcon {
            anchors.centerIn: parent
            icon: "memory"
            iconSize: 14
            iconColor: "#8c977d"
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        font.family: "Google Sans Flex"
        font.pixelSize: 16
        color: "#ebedfb"
        text: Math.round(root.cpuUsage * 100)
    }
}
