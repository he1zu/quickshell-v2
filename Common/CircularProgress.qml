import QtQuick

Item {
    id: root

    property real progress: 0.0  // 0.0 to 1.0
    property color progressColor: "#7dc4e4"
    property real ringWidth: 3
    property real implicitSize: 25
    property alias iconText: icon.text
    property alias iconColor: icon.color
    property alias iconFont: icon.font

    implicitWidth: root.implicitSize
    implicitHeight: root.implicitSize

    Canvas {
        id: canvas
        anchors.fill: parent

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();

            var cx = width / 2;
            var cy = height / 2;
            var outerRadius = Math.min(width, height) / 2 - 1;
            var innerRadius = outerRadius - root.ringWidth;

            // Background circle
            ctx.beginPath();
            ctx.arc(cx, cy, outerRadius, 0, 2 * Math.PI);
            ctx.fillStyle = "transparent";
            ctx.fill();

            // Progress ring
            if (root.progress > 0) {
                ctx.beginPath();
                ctx.arc(cx, cy, outerRadius, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * root.progress);
                ctx.arc(cx, cy, innerRadius, -Math.PI / 2 + 2 * Math.PI * root.progress, -Math.PI / 2, true);
                ctx.closePath();
                ctx.fillStyle = root.progressColor;
                ctx.fill();
            }
        }

        Connections {
            target: root
            function onProgressChanged() {
                canvas.requestPaint();
            }
            function onBackgroundColorChanged() {
                canvas.requestPaint();
            }
            function onProgressColorChanged() {
                canvas.requestPaint();
            }
            function onRingWidthChanged() {
                canvas.requestPaint();
            }
        }

        Component.onCompleted: requestPaint()
    }

    Text {
        id: icon
        anchors.centerIn: parent
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 17
        color: "#181825"
        text: ""
    }
}
