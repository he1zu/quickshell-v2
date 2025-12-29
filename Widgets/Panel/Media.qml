import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Row {
    id: root
    spacing: 6

    property real mediaProgress: 0
    property string mediaTitle: ""
    property int mediaLength: 0
    property int mediaPosition: 0
    property bool isPlaying: false
    property bool hasMedia: false

    Process {
        id: mediaProc
        command: ["sh", "-c", "playerctl metadata --format '{{title}}|{{mpris:length}}|{{position}}|{{status}}'"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                if (!data || data.trim() === "") {
                    root.hasMedia = false;
                    root.mediaTitle = "";
                    root.mediaProgress = 0;
                    return;
                }

                var parts = data.trim().split("|");
                if (parts.length >= 4) {
                    root.hasMedia = true;
                    root.mediaTitle = parts[0] || "Unknown";
                    root.mediaLength = parseInt(parts[1]) / 1000000;
                    root.mediaPosition = parseInt(parts[2]) / 1000000;
                    root.isPlaying = parts[3] === "Playing";

                    if (root.mediaLength > 0) {
                        root.mediaProgress = Math.min(root.mediaPosition / root.mediaLength, 1.0);
                    } else {
                        root.mediaProgress = 0;
                    }
                }
            }
        }
        onExited: (code, status) => {
            if (code !== 0) {
                root.hasMedia = false;
                root.mediaTitle = "";
                root.mediaProgress = 0;
            }
        }
    }

    Timer {
        interval: 100
        running: true
        repeat: true
        onTriggered: {
            mediaProc.running = true;
        }
    }

    Timer {
        interval: 100
        running: root.isPlaying && root.hasMedia
        repeat: true
        onTriggered: {
            if (root.mediaLength > 0) {
                root.mediaPosition = Math.min(root.mediaPosition + 0.1, root.mediaLength);
                root.mediaProgress = Math.min(root.mediaPosition / root.mediaLength, 1.0);
            }
        }
    }

    CircularProgress {
        anchors.verticalCenter: parent.verticalCenter
        progress: root.mediaProgress
        ringWidth: 2.5
        progressColor: "#8c977d"

        MaterialIcon {
            anchors.centerIn: parent
            icon: "music_note"
            iconSize: 14
            iconColor: "#8c977d"
        }
    }

    Item {
        id: marqueeContainer
        width: 220
        height: 25
        anchors.verticalCenter: parent.verticalCenter
        clip: true

        TextMetrics {
            id: mediaTitleMetrics
            font: mediaTitleText.font
            text: root.mediaTitle
        }

        TextMetrics {
            id: separatorMetrics
            font: mediaTitleText.font
            text: "  •  "
        }

        property bool shouldMarquee: root.hasMedia && mediaTitleMetrics.advanceWidth > width
        property real loopDistance: mediaTitleMetrics.advanceWidth + separatorMetrics.advanceWidth

        Item {
            id: textContainer
            anchors.fill: parent
            
            Text {
                id: mediaTitleText
                // Center based on visual cap height, not full font metrics
                anchors.verticalCenter: parent.verticalCenter
                x: marqueeContainer.shouldMarquee ? marqueeX : (parent.width - implicitWidth) / 2
                
                font.family: "Google Sans Flex"
                font.pixelSize: 17
                color: "#ebedfb"
                
                // Add equal padding to normalize vertical space
                topPadding: 4
                bottomPadding: 4

                property real marqueeX: 0

                text: {
                    if (!root.hasMedia)
                        return "No Media";
                    if (marqueeContainer.shouldMarquee) {
                        return root.mediaTitle + "  •  " + root.mediaTitle + "  •  " + root.mediaTitle;
                    }
                    return root.mediaTitle;
                }

                NumberAnimation on marqueeX {
                    running: marqueeContainer.shouldMarquee
                    loops: Animation.Infinite
                    from: 0
                    to: -marqueeContainer.loopDistance
                    duration: marqueeContainer.loopDistance * 20
                    easing.type: Easing.Linear

                    onStopped: {
                        mediaTitleText.marqueeX = 0;
                    }
                }
            }
        }
    }
}
