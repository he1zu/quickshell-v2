import QtQuick
import qs.Services
import qs.Widgets.Notifications

Item {
    NotifService {
        id: notificationService
    }

    NotifBody {
        service: notificationService
    }
}
