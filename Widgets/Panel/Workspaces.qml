import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import Qt5Compat.GraphicalEffects

Row {
    id: root
    spacing: 8

    property int minWorkspaces: 5
    property int maxIconSlots: 10  // Stable maximum for icon slots

    // Calculate actual workspace count dynamically with stability
    property int workspaceCount: {
        let maxId = minWorkspaces;
        const workspaces = Hyprland.workspaces.values;
        for (let i = 0; i < workspaces.length; i++) {
            if (workspaces[i].id > maxId) {
                maxId = workspaces[i].id;
            }
        }
        return maxId;
    }

    // Stable maximum to prevent Repeater recreation
    property int stableMax: workspaceCount

    onWorkspaceCountChanged: {
        if (workspaceCount > stableMax) {
            stableMax = workspaceCount;
        }
    }

    Repeater {
        model: root.stableMax

        delegate: Rectangle {
            id: ws

            /* ---------------- Workspace state ---------------- */

            property int workspaceId: index + 1

            // Direct binding to workspace
            property var workspace: {
                const workspaces = Hyprland.workspaces.values;
                for (let i = 0; i < workspaces.length; i++) {
                    if (workspaces[i].id === workspaceId) {
                        return workspaces[i];
                    }
                }
                return null;
            }

            property bool exists: workspace !== null
            property bool isActive: Hyprland.focusedWorkspace?.id === workspaceId

            /* authoritative window presence */
            property bool hasWindows: {
                if (!workspace)
                    return false;
                const toplevels = workspace.toplevels?.values ?? [];
                return toplevels.length > 0;
            }

            /* FIXED: Stable window list with proper reactivity and ordering */
            property var windowsList: {
                if (!workspace)
                    return [];

                const wsToplevels = workspace.toplevels?.values ?? [];
                const allToplevels = ToplevelManager.toplevels.values ?? [];

                // Force update on changes
                const dummy = wsToplevels.length + allToplevels.length;

                // Build array with window objects and their stack positions
                const windowData = [];

                for (let i = 0; i < wsToplevels.length; i++) {
                    const wsToplevel = wsToplevels[i];
                    const wsAddr = wsToplevel.address;

                    for (let j = 0; j < allToplevels.length; j++) {
                        const toplevel = allToplevels[j];
                        const hyprToplevel = toplevel.HyprlandToplevel;

                        if (hyprToplevel && hyprToplevel.address === wsAddr) {
                            windowData.push({
                                toplevel: toplevel,
                                stackIndex: wsToplevel.stackIndex ?? 0
                            });
                            break;
                        }
                    }
                }

                // Sort by stack index (higher = on top)
                windowData.sort((a, b) => b.stackIndex - a.stackIndex);

                // Extract just the toplevels
                return windowData.map(w => w.toplevel);
            }

            property int iconCount: windowsList.length

            // Track maximum icons we've ever had for stable slots
            property int maxIconsEverSeen: iconCount
            onIconCountChanged: {
                if (iconCount > maxIconsEverSeen) {
                    maxIconsEverSeen = iconCount;
                }
            }

            /* ---------------- Expansion ---------------- */

            property bool expanded: isActive && hasWindows
            property real expansion: expanded ? 1.0 : 0.0

            Behavior on expansion {
                NumberAnimation {
                    duration: 260
                    easing.type: Easing.OutCubic
                }
            }

            /* ---------------- Layout ---------------- */

            property int dotSize: 10
            property int pillHeight: 25
            property int iconSize: 20
            property int iconSpacing: 2
            property int pillPadding: 8

            property int targetWidth: {
                const visibleIcons = Math.min(iconCount, root.maxIconSlots);
                return pillPadding + visibleIcons * iconSize + Math.max(0, visibleIcons - 1) * iconSpacing;
            }

            property real animatedPillWidth: targetWidth

            Behavior on animatedPillWidth {
                enabled: ws.expanded
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }

            visible: workspaceId <= root.workspaceCount

            width: dotSize + expansion * (animatedPillWidth - dotSize)
            height: dotSize + expansion * (pillHeight - dotSize)
            radius: height / 2

            color: isActive ? "#8c977d" : "#3d3d3d"
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color {
                ColorAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            /* ---------------- Icons (STABLE SLOTS) ---------------- */

            Row {
                anchors.centerIn: parent
                spacing: ws.iconSpacing

                opacity: ws.expansion
                y: (1.0 - ws.expansion) * 6

                Repeater {
                    model: root.maxIconSlots  // STABLE: never changes

                    delegate: Item {
                        id: iconSlot
                        width: ws.iconSize
                        height: ws.iconSize

                        property bool hasWindow: index < ws.iconCount
                        property var window: hasWindow ? ws.windowsList[index] : null

                        visible: hasWindow
                        opacity: hasWindow ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutCubic
                            }
                        }

                        // Compute icon path with proper reactivity
                        function getIconPath() {
                            if (!window)
                                return "";

                            let name = window.appId || "";
                            if (!name)
                                return "";

                            let path = Quickshell.iconPath(name, "");
                            if (path)
                                return path;

                            path = Quickshell.iconPath(name.toLowerCase(), "");
                            if (path)
                                return path;

                            const lower = name.toLowerCase();
                            if (lower.includes("zen"))
                                return Quickshell.iconPath("firefox", "");
                            if (lower.includes("chrom"))
                                return Quickshell.iconPath("chromium", "");

                            return "";
                        }

                        property string iconPath: getIconPath()

                        // Force re-evaluation when window or windowsList changes
                        Connections {
                            target: ws
                            function onWindowsListChanged() {
                                iconSlot.iconPath = iconSlot.getIconPath();
                            }
                        }

                        IconImage {
                            id: icon
                            anchors.fill: parent
                            visible: false
                            source: iconSlot.iconPath
                        }

                        Desaturate {
                            anchors.fill: icon
                            source: icon
                        }

                        ColorOverlay {
                            anchors.fill: icon
                            source: icon
                            color: "#8c977d"
                            opacity: 0.4
                        }
                    }
                }
            }
        }
    }
}
