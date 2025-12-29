import QtQuick
import Quickshell.Hyprland
import Quickshell.Wayland

Column {
    id: root
    spacing: -5
    anchors.verticalCenter: parent.verticalCenter
    
    property var activeToplevel: ToplevelManager.activeToplevel
    property var focusedWorkspace: Hyprland.focusedWorkspace
    
    // Get the biggest/last window in the current workspace as fallback
    property var fallbackWindow: {
        if (!focusedWorkspace) return null;
        const toplevels = focusedWorkspace.toplevels?.values ?? [];
        return toplevels.length > 0 ? toplevels[toplevels.length - 1] : null;
    }
    
    // Use active window if it's activated, otherwise use fallback
    property bool useActiveToplevel: activeToplevel?.activated ?? false
    
    property string windowClass: {
        if (useActiveToplevel && activeToplevel) {
            return activeToplevel.appId || activeToplevel.HyprlandToplevel?.class || "";
        }
        if (fallbackWindow) {
            return fallbackWindow.class || "";
        }
        return "";
    }
    
    property string windowTitle: {
        let title = "";
        
        if (useActiveToplevel && activeToplevel) {
            title = activeToplevel.title || "";
        } else if (fallbackWindow) {
            title = fallbackWindow.title || "";
        }
        
        if (!title) return "";
        
        if (title.length > 50) {
            return title.substring(0, 50) + " ...";
        }
        return title;
    }
    
    Text {
        id: classText
        text: root.windowClass || "Desktop"
        color: "#585858"
        font {
            pixelSize: 12
            family: "Google Sans Flex"
        }
        opacity: 0.8
    }
    
    Text {
        id: titleText
        text: root.windowTitle || "No active window"
        color: "#e8e3e3"
        font {
            pixelSize: 17
            family: "Google Sans Flex"
        }
    }
}
