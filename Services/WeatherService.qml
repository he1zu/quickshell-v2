pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool available: false
    property bool loading: false
    property int temperature: 0
    property string weatherCode: "0"
    property bool isDay: true
    
    property var location: null
    property int updateInterval: 900000 // 15 minutes
    property int lastFetchTime: 0
    property int minFetchInterval: 30000 // 30 seconds minimum between fetches

    readonly property var lowPriorityCmd: ["nice", "-n", "19", "ionice", "-c3"]
    readonly property var curlBaseCmd: ["curl", "-sS", "--fail", "--connect-timeout", "3", "--max-time", "6", "--limit-rate", "100k", "--compressed"]

    function getWeatherApiUrl() {
        if (!location) {
            return null;
        }

        const params = [
            "latitude=" + location.latitude,
            "longitude=" + location.longitude,
            "current=temperature_2m,weather_code,is_day",
            "timezone=auto"
        ];

        return "https://api.open-meteo.com/v1/forecast?" + params.join('&');
    }

    function getLocationFromIP() {
        ipLocationFetcher.running = true;
    }

    function fetchWeather() {
        if (!location) {
            getLocationFromIP();
            return;
        }

        if (weatherFetcher.running) {
            return;
        }

        const now = Date.now();
        if (now - root.lastFetchTime < root.minFetchInterval) {
            return;
        }

        const apiUrl = getWeatherApiUrl();
        if (!apiUrl) {
            return;
        }

        root.lastFetchTime = now;
        root.loading = true;
        const weatherCmd = lowPriorityCmd.concat(["curl", "-sS", "--fail", "--connect-timeout", "3", "--max-time", "6", "--limit-rate", "150k", "--compressed"]);
        weatherFetcher.command = weatherCmd.concat([apiUrl]);
        weatherFetcher.running = true;
    }

    function forceRefresh() {
        root.lastFetchTime = 0;
        fetchWeather();
    }

    // Fetch location from IP
    Process {
        id: ipLocationFetcher
        command: lowPriorityCmd.concat(curlBaseCmd).concat(["http://ip-api.com/json/"])
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                if (!raw || raw[0] !== "{") {
                    console.log("Failed to get location");
                    return;
                }

                try {
                    const data = JSON.parse(raw);

                    if (data.status === "fail") {
                        throw new Error("IP location lookup failed");
                    }

                    const lat = parseFloat(data.lat);
                    const lon = parseFloat(data.lon);

                    if (isNaN(lat) || isNaN(lon)) {
                        throw new Error("Invalid location data");
                    }

                    root.location = {
                        latitude: lat,
                        longitude: lon
                    };
                    
                    fetchWeather();
                } catch (e) {
                    console.log("Location error:", e);
                }
            }
        }

        onExited: exitCode => {
            if (exitCode !== 0) {
                console.log("Location fetch failed with code:", exitCode);
            }
        }
    }

    // Fetch weather data
    Process {
        id: weatherFetcher
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                if (!raw || raw[0] !== "{") {
                    root.loading = false;
                    return;
                }

                try {
                    const data = JSON.parse(raw);

                    if (!data.current) {
                        throw new Error("No weather data available");
                    }

                    root.temperature = Math.round(data.current.temperature_2m || 0);
                    root.weatherCode = String(data.current.weather_code || 0);
                    root.isDay = Boolean(data.current.is_day);
                    root.available = true;
                    root.loading = false;
                } catch (e) {
                    console.log("Weather parse error:", e);
                    root.loading = false;
                }
            }
        }

        onExited: exitCode => {
            if (exitCode !== 0) {
                console.log("Weather fetch failed with code:", exitCode);
                root.loading = false;
            }
        }
    }

    // Auto-update timer
    Timer {
        interval: root.updateInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.fetchWeather()
    }
}
