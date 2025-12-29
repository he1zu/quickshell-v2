import QtQuick

Text {
    id: root

    property string icon: ""
    property alias iconSize: root.font.pixelSize
    property alias iconColor: root.color

    font.family: "Material Symbols Rounded"
    font.pixelSize: 20
    font.styleName: "Regular"
    color: "#ffffff"
    text: icon
    textFormat: Text.PlainText
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
