import QtQuick
import Quickshell.Services.Notifications

Item {
    id: root
    property var notificationWindows: []

    NotificationServer {
        id: notificationServer

        onNotification: function (notification) {
            for (let i = 0; i < notificationWindows.length; i++) {
                const window = notificationWindows[i];
                if (window && window.createNotification) {
                    window.createNotification(notification);
                }
            }
        }
    }

    function registerWindow(window) {
        notificationWindows.push(window);
    }

    function unregisterWindow(window) {
        const index = notificationWindows.indexOf(window);
        if (index > -1) {
            notificationWindows.splice(index, 1);
        }
    }
}
