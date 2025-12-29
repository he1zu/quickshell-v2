import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Item {
    id: root
    width: 30
    height: 30
    
    property bool isConnected: false
    property bool isEthernet: false
    property int signalStrength: 0
    property bool isHovered: false
    
    Component.onCompleted: {
        updateStatus()
    }
    
    function updateStatus() {
        checkWifiProc.running = true
        checkEthernetProc.running = true
    }
    
    // Check WiFi status
    Process {
        id: checkWifiProc
        command: ["sh", "-c", "nmcli -t -f ACTIVE,SIGNAL,SSID dev wifi | grep '^yes'"]
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                if (data && data.trim() !== "") {
                    root.isConnected = true;
                    root.isEthernet = false;
                    const parts = data.trim().split(":");
                    if (parts.length >= 2) {
                        root.signalStrength = parseInt(parts[1]) || 0;
                    }
                } else {
                    root.isConnected = false;
                    root.signalStrength = 0;
                }
            }
        }
        
        onExited: (code) => {
            if (code !== 0) {
                root.isConnected = false;
                root.signalStrength = 0;
            }
        }
    }
    
    // Check Ethernet status
    Process {
        id: checkEthernetProc
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE dev | grep '^ethernet:connected'"]
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                if (data && data.trim() !== "") {
                    root.isConnected = true;
                    root.isEthernet = true;
                }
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
        color:  "transparent"
        
        MaterialIcon {
            anchors.centerIn: parent
            icon: {
                if (!root.isConnected) return "signal_wifi_off";
                if (root.isEthernet) return "network_wifi";
                if (root.signalStrength >= 75) return "network_wifi";
                if (root.signalStrength >= 50) return "network_wifi_3_bar";
                if (root.signalStrength >= 25) return "network_wifi_2_bar";
                return "network_wifi_1_bar";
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
            // Open network settings (you can customize this)
            openSettingsProc.running = true
        }
    }
    
    Process {
        id: openSettingsProc
        command: ["nm-connection-editor"]
        running: false
    }
}
