import Quickshell
import Quickshell.Wayland
import QtQuick
import Qt5Compat.GraphicalEffects

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: snowWindow
            screen: modelData

            // Layer shell properties for positioning
            anchors {
                left: true
                top: true
                right: true
                bottom: true
            }
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.exclusiveZone: -1

            // Transparent background
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                color: "transparent"

                // Snow particles
                Repeater {
                    model: 50

                    Image {
                        id: snowflake
                        source: "../Assets/snowflake.svg"

                        width: Math.random() * 20 + 10
                        height: width
                        opacity: Math.random() * 0.6 + 0.4

                        // Keep Glow and ColorOverlay effects
                        layer.enabled: true
                        layer.effect: Item {
                            ColorOverlay {
                                id: colorOverlay
                                anchors.fill: parent
                                source: snowflake
                                color: "#e8e3e3"
                            }

                            Glow {
                                anchors.fill: parent
                                source: colorOverlay
                                radius: 8
                                samples: 17
                                color: "#e8e3e3"
                                spread: 0.3
                            }
                        }

                        // Snowflake properties
                        property real startX: Math.random() * (parent.width + 200) - 100
                        property real startY: -100 - Math.random() * parent.height
                        property real speed: Math.random() * 60 + 50
                        property real rotationSpeed: Math.random() * 2 + 0.5
                        property real drift: (Math.random() - 0.5) * 50

                        Component.onCompleted: {
                            x = startX;
                            y = startY;
                        }

                        // Rotation animation for snowflakes (no change)
                        RotationAnimation on rotation {
                            from: 0
                            to: 360
                            duration: (1 / snowflake.rotationSpeed) * 10000
                            loops: Animation.Infinite
                            running: true
                        }

                        // Falling animation with optimized looping
                        ParallelAnimation {
                            loops: Animation.Infinite
                            running: true

                            // Y-position falling animation
                            NumberAnimation {
                                target: snowflake
                                property: "y"
                                from: snowflake.startY
                                to: parent.height + 100
                                duration: snowflake.speed * 1000
                                easing.type: Easing.Linear
                            }

                            // X-position drift animation
                            NumberAnimation {
                                target: snowflake
                                property: "x"
                                from: snowflake.startX
                                to: snowflake.startX + snowflake.drift
                                duration: (snowflake.speed * 1000) / 2
                                easing.type: Easing.InOutSine
                            }

                            NumberAnimation {
                                target: snowflake
                                property: "x"
                                from: snowflake.startX + snowflake.drift
                                to: snowflake.startX
                                duration: (snowflake.speed * 1000) / 2
                                easing.type: Easing.InOutSine
                            }
                        }
                    }
                }
            }
        }
    }
}
