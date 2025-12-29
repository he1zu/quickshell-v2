import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Item {
    id: root
    width: 30
    height: 30
    
    property bool isHovered: false
    
    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "transparent"
        
        MaterialIcon {
            anchors.centerIn: parent
            icon: "screenshot_region"
            iconSize: 20
            iconColor:  "#e8e3e3"
            
        }
    }
    
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onEntered: root.isHovered = true
        onExited: root.isHovered = false
        
        onClicked: {
            screenshotProc.running = true
        }
    }
    
    Process {
        id: screenshotProc
        command: ["sh", "-c", "grimblast --notify --freeze save area ~/Pictures/Screenshots/screenshot_$(date +%Y%m%d_%H%M%S).png"]
        running: false
    }
}
