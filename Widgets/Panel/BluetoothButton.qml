import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
        

Item {
    id: root
    width: 30
    height: 30
    
    property bool isEnabled: false
    property bool isConnected: false
    property bool isHovered: false
    
    Component.onCompleted: {
        updateStatus()
    }
    
    function updateStatus() {
        checkBluetoothProc.running = true
    }
    
    // Check Bluetooth status
    Process {
        id: checkBluetoothProc
        command: ["sh", "-c", "bluetoothctl show | grep 'Powered:'"]
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                root.isEnabled = data.includes("yes");
                if (root.isEnabled) {
                    checkConnectionProc.running = true;
                } else {
                    root.isConnected = false;
                }
            }
        }
    }
    
    Process {
        id: checkConnectionProc
        command: ["sh", "-c", "bluetoothctl info | grep 'Connected: yes'"]
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                root.isConnected = data.trim() !== "";
            }
        }
        
        onExited: (code) => {
            if (code !== 0) {
                root.isConnected = false;
            }
        }
    }
    
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.updateStatus()
    }
    
    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "transparent"
        
        MaterialIcon {
            anchors.centerIn: parent
            icon: {
                if (!root.isEnabled) return "bluetooth_disabled";
                if (root.isConnected) return "bluetooth_connected";
                return "bluetooth";
            }
            iconSize: 18
            iconColor: "#e8e3e3"
        }
    }
    
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onEntered: root.isHovered = true
        onExited: root.isHovered = false
        
        onClicked: {
            // Open bluetooth settings (you can customize this)
            openSettingsProc.running = true
        }
    }
    
    Process {
        id: openSettingsProc
        command: ["blueman-manager"]
        running: false
    }
}
