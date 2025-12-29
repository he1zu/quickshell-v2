import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Item {
    id: root
    width: 30
    height: 30
    
    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "transparent"
        
        MaterialIcon {
            anchors.centerIn: parent
            icon: "power_settings_new"
            iconSize: 18
            iconColor: "#e8e3e3"
        }
    }
    
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
            powerMenuProc.running = true
        }
    }
    
    Process {
        id: powerMenuProc
        command: ["wlogout"]
        running: false
    }
}
