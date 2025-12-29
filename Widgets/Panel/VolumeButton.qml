import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Item {
    id: root
    width: 30
    height: 30
    
    property int volume: 50
    property bool isMuted: false
    property bool isHovered: false
    property int lastNotifiedVolume: -1
    property bool lastNotifiedMuteState: false
    property bool volumeChangeInProgress: false
    
    Component.onCompleted: {
        updateVolume()
    }
    
    Timer {
        id: notificationDelayTimer
        interval: 1000
        onTriggered: {
            root.volumeChangeInProgress = false;
            root.sendNotification();
        }
    }
    
    function updateVolume() {
        getVolumeProc.running = true
    }
    
    function sendNotification() {
        const iconName = root.isMuted || root.volume === 0 ? "audio-volume-muted" : 
                         root.volume < 33 ? "audio-volume-low" :
                         root.volume < 66 ? "audio-volume-medium" : "audio-volume-high";
        const summary = root.isMuted ? "Volume Muted" : "Volume Unmuted";
        const body = root.isMuted ? "Audio output muted" : "Audio output unmuted";
        
        notifyProc.command = ["notify-send", "-a", "Volume Control", "-i", iconName, "-t", "2000", summary, body];
        notifyProc.running = true;
    }
    
    Process {
        id: notifyProc
        running: false
    }
    
    // Get current volume
    Process {
        id: getVolumeProc
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                // Output format: "Volume: 0.50" or "Volume: 0.50 [MUTED]"
                const parts = data.trim().split(" ");
                if (parts.length >= 2) {
                    const vol = parseFloat(parts[1]);
                    const newVolume = Math.round(vol * 100);
                    const newMuteState = data.includes("[MUTED]");
                    
                    // Update state
                    root.volume = newVolume;
                    root.isMuted = newMuteState;
                    
                    // Check if mute state changed - send notification immediately
                    if (root.lastNotifiedMuteState !== newMuteState && root.lastNotifiedVolume !== -1) {
                        root.lastNotifiedVolume = newVolume;
                        root.lastNotifiedMuteState = newMuteState;
                        notificationDelayTimer.stop();
                        root.sendNotification();
                    } 
                    // Check if volume changed
                    else if (!newMuteState && root.lastNotifiedVolume !== newVolume && root.lastNotifiedVolume !== -1) {
                        root.volumeChangeInProgress = true;
                        root.lastNotifiedVolume = newVolume;
                        root.lastNotifiedMuteState = newMuteState;
                        notificationDelayTimer.restart();
                    }
                    else if (root.lastNotifiedVolume === -1) {
                        // First time initialization
                        root.lastNotifiedVolume = newVolume;
                        root.lastNotifiedMuteState = newMuteState;
                    }
                }
            }
        }
    }
    
    Timer {
        interval: 100
        running: true
        repeat: true
        onTriggered: root.updateVolume()
    }
    
    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "transparent"
        
        MaterialIcon {
            anchors.centerIn: parent
            icon: {
                if (root.isMuted || root.volume === 0) return "volume_off";
                if (root.volume < 33) return "volume_mute";
                if (root.volume < 66) return "volume_down";
                return "volume_up";
            }
            iconSize: 18
            iconColor: "#e8e3e3"
        }
    }
    
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        
        onEntered: root.isHovered = true
        onExited: root.isHovered = false
        
        onWheel: wheel => {
            const delta = wheel.angleDelta.y > 0 ? 5 : -5;
            const newVolume = Math.max(0, Math.min(100, root.volume + delta));
            
            // Set volume using wpctl
            setVolumeProc.command = ["sh", "-c", `wpctl set-volume @DEFAULT_AUDIO_SINK@ ${newVolume}%`];
            setVolumeProc.running = true;
            
            // Unmute if muted
            if (root.isMuted) {
                unmuteProc.running = true
            }
        }
        
        onClicked: {
            // Toggle mute
            toggleMuteProc.running = true
        }
    }
    
    Process {
        id: setVolumeProc
        running: false
        onExited: root.updateVolume()
    }
    
    Process {
        id: toggleMuteProc
        command: ["sh", "-c", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"]
        running: false
        onExited: root.updateVolume()
    }
    
    Process {
        id: unmuteProc
        command: ["sh", "-c", "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0"]
        running: false
        onExited: root.updateVolume()
    }
}
