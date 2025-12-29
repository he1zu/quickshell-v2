import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.Services

// Simple Weather Display Component
RowLayout {
    id: root

    spacing: 4

    // Path to your SVG assets
    readonly property string assetsPath: Qt.resolvedUrl("../../Assets/")

    // Map weather code to your SVG filename
    function getWeatherIcon(code, day) {
        const iconMap = day ? {
            "0": "clear_day",
            "1": "clear_day",
            "2": "partly_cloudy_day",
            "3": "cloud",
            "45": "foggy",
            "48": "foggy",
            "51": "rainy",
            "53": "rainy",
            "55": "rainy",
            "56": "rainy",
            "57": "rainy",
            "61": "rainy",
            "63": "rainy",
            "65": "rainy",
            "66": "rainy",
            "67": "rainy",
            "71": "cloudy_snowing",
            "73": "cloudy_snowing",
            "75": "snowing_heavy",
            "77": "cloudy_snowing",
            "80": "rainy",
            "81": "rainy",
            "82": "rainy",
            "85": "cloudy_snowing",
            "86": "snowing_heavy",
            "95": "thunderstorm",
            "96": "thunderstorm",
            "99": "thunderstorm"
        } : {
            "0": "clear_night",
            "1": "clear_night",
            "2": "partly_cloudy_night",
            "3": "cloud",
            "45": "foggy",
            "48": "foggy",
            "51": "rainy",
            "53": "rainy",
            "55": "rainy",
            "56": "rainy",
            "57": "rainy",
            "61": "rainy",
            "63": "rainy",
            "65": "rainy",
            "66": "rainy",
            "67": "rainy",
            "71": "cloudy_snowing",
            "73": "cloudy_snowing",
            "75": "snowing_heavy",
            "77": "cloudy_snowing",
            "80": "rainy",
            "81": "rainy",
            "82": "rainy",
            "85": "cloudy_snowing",
            "86": "snowing_heavy",
            "95": "thunderstorm",
            "96": "thunderstorm",
            "99": "thunderstorm"
        };

        return iconMap[String(code)] || "cloud";
    }

    // Temperature text (now on the left)
    Text {
        id: tempText
        text: WeatherService.available ? WeatherService.temperature + "°C" : "..."
        font.pixelSize: 40
        font.weight: Font.Regular
        color: "#e8e3e3"
        anchors.verticalCenter: parent.verticalCenter
    }

    // Weather icon container (now on the right, bigger)
    Item {
        Layout.preferredWidth: 60
        Layout.preferredHeight: 60

        Image {
            id: weatherIcon
            anchors.fill: parent
            source: assetsPath + getWeatherIcon(WeatherService.weatherCode, WeatherService.isDay) + ".svg"
            sourceSize.width: 80
            sourceSize.height: 80
            visible: false
        }

        MultiEffect {
            anchors.fill: weatherIcon
            source: weatherIcon
            colorization: 1.0
            colorizationColor: "#e8e3e3"
            visible: WeatherService.available
        }
    }
}
