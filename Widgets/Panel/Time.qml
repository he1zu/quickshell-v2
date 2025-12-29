import QtQuick

Item {
    id: root
    width: 220  // Match Media widget's marqueeContainer width
    implicitHeight: clock.implicitHeight

    Text {
        id: clock
        anchors.centerIn: parent
        color: "#e8e3e3"
        font {
            pixelSize: 17
            family: "Google Sans Flex"
        }
        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clock.text = Qt.formatDateTime(new Date(), "HH:mm · ddd, d/M")
        }
        Component.onCompleted: {
            text = Qt.formatDateTime(new Date(), "HH:mm · ddd, d/M");
        }
    }
}
