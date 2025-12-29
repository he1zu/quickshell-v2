import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Item {
    id: root
    width: 30
    height: 30
    
    property int brightness: 50
    
    Component.onCompleted: {
        updateBrightness()
    }
    
    function updateBrightness() {
        getBrightnessProc.running = true
    }
    
    Process {
        id: getBrightnessProc
        command: ["sh", "-c", "brightnessctl | grep -oP '\\d+(?=%)' | head -1"]
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                const percent = parseInt(data.trim());
                if (!isNaN(percent)) {
                    root.brightness = percent;
                }
            }
        }
    }
    
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: root.updateBrightness()
    }
    
    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "transparent"
        
        MaterialIcon {
            anchors.centerIn: parent
            icon: "sunny"
            iconSize: 18
            iconColor: "#e8e3e3"
        }
    }
    
    MouseArea {
        anchors.fill: parent
        
        onWheel: wheel => {
            const delta = wheel.angleDelta.y > 0 ? 5 : -5;
            const newBrightness = Math.max(0, Math.min(100, root.brightness + delta));
            root.brightness = newBrightness;
            
            setBrightnessProc.command = ["brightnessctl", "set", `${newBrightness}%`];
            setBrightnessProc.running = true;
        }
    }
    
    Process {
        id: setBrightnessProc
        running: false
        onExited: root.updateBrightness()
    }
}
