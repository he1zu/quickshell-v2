import QtQuick

Rectangle {
    id: root

    default property alias content: contentItem.children
    property int padding: 8
    property int spacing: 8

    color: "#1e1e1e"
    radius: 10

    implicitWidth: contentItem.width + padding * 2
    implicitHeight: 33

    Row {
        id: contentItem
        anchors.centerIn: parent
        spacing: root.spacing
    }
}
