pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls
import Quickshell.Services.Mpris
import Quickshell.Io

Rectangle {
id: rect

required property MprisPlayer player

// Styling properties - customize these!
property color backgroundColor: “#1a1a1a”
property color primaryColor: “#bb86fc”
property color secondaryColor: “#03dac6”
property color surfaceColor: “#2d2d2d”
property color textColor: “#ffffff”
property real scaleFactor: 1.0
property real cornerRadius: 20

// Lyrics state
property var lyricsLines: []
property string currentLyrics: “”
property int currentLyricIndex: -1
property bool lyricsLoading: false

clip: true
color: backgroundColor
radius: cornerRadius * scaleFactor
width: 400
height: 700

// Watch for track changes to fetch new lyrics
Connections {
target: player
function onTrackTitleChanged() {
fetchLyrics()
}
}

Component.onCompleted: {
fetchLyrics()
}

// Album Art Section
Image {
id: imgDisk

anchors.horizontalCenter: rect.horizontalCenter
fillMode: Image.PreserveAspectCrop
height: width
layer.enabled: true
layer.smooth: true
mipmap: true
rotation: 0
smooth: true
source: player.trackArtUrl
width: rect.width - (60 * scaleFactor)
y: 100 * scaleFactor

layer.effect: MultiEffect {
  antialiasing: true
  maskEnabled: true
  maskSpreadAtMin: 1.0
  maskThresholdMax: 1.0
  maskThresholdMin: 0.5

  maskSource: Rectangle {
    width: imgDisk.width
    height: imgDisk.height
    radius: width / 2
    color: "white"
  }
}

Behavior on rotation {
  NumberAnimation {
    duration: 500
    easing.type: Easing.Linear
  }
}

Behavior on scale {
  NumberAnimation {
    duration: 300
    easing.type: Easing.OutCubic
  }
}

}

// Rotation timer for playing state
Timer {
id: rotateTimer
interval: 500
repeat: true
running: player.isPlaying
onTriggered: imgDisk.rotation += 3
}

// Lyrics sync timer
Timer {
id: lyricsSyncTimer
interval: 100
repeat: true
running: player.isPlaying && lyricsLines.length > 0
onTriggered: updateCurrentLyric()
}

MouseArea {
id: diskMouseArea
anchors.centerIn: imgDisk
width: imgDisk.width
height: imgDisk.height
hoverEnabled: true

onClicked: {
  player.togglePlaying()
}
onEntered: {
  imgDisk.scale = 0.95
}
onExited: {
  imgDisk.scale = 1.0
}

}

// Track Info Section
ColumnLayout {
anchors.bottom: imgDisk.top
anchors.bottomMargin: 10 * scaleFactor
anchors.left: parent.left
anchors.margins: 20 * scaleFactor
anchors.right: parent.right
anchors.top: parent.top
spacing: 5

Item { Layout.fillHeight: true }

Text {
  Layout.fillWidth: true
  color: primaryColor
  elide: Text.ElideRight
  font.bold: true
  font.pointSize: 16 * scaleFactor
  horizontalAlignment: Text.AlignHCenter
  text: player.trackTitle || "No Track"
  wrapMode: Text.NoWrap
}

Text {
  Layout.fillWidth: true
  color: secondaryColor
  elide: Text.ElideRight
  font.pointSize: 12 * scaleFactor
  horizontalAlignment: Text.AlignHCenter
  text: player.trackArtist || "Unknown Artist"
  wrapMode: Text.NoWrap
}

Text {
  Layout.fillWidth: true
  color: textColor
  elide: Text.ElideRight
  font.pointSize: 10 * scaleFactor
  horizontalAlignment: Text.AlignHCenter
  opacity: 0.7
  text: player.trackAlbum || ""
  wrapMode: Text.NoWrap
}

}

// Progress Bar Section
ColumnLayout {
anchors.top: imgDisk.bottom
anchors.topMargin: 20 * scaleFactor
anchors.left: parent.left
anchors.right: parent.right
anchors.leftMargin: 30 * scaleFactor
anchors.rightMargin: 30 * scaleFactor
spacing: 8

// Time labels
RowLayout {
  Layout.fillWidth: true
  
  Text {
    id: currentTimeLabel
    color: textColor
    font.pointSize: 9 * scaleFactor
    opacity: 0.8
    text: formatTime(player.position)
  }
  
  Item { Layout.fillWidth: true }
  
  Text {
    id: totalTimeLabel
    color: textColor
    font.pointSize: 9 * scaleFactor
    opacity: 0.8
    text: formatTime(player.length)
  }
}

// Progress bar
Rectangle {
  Layout.fillWidth: true
  Layout.preferredHeight: 6 * scaleFactor
  color: surfaceColor
  radius: 3 * scaleFactor

  Rectangle {
    id: progressFill
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    width: parent.width * (player.length > 0 ? player.position / player.length : 0)
    color: primaryColor
    radius: parent.radius

    Behavior on width {
      NumberAnimation {
        duration: 200
        easing.type: Easing.OutCubic
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: mouse => {
      if (player.length > 0) {
        let newPosition = (mouse.x / width) * player.length
        player.position = newPosition
      }
    }
  }
}

}

// Control Buttons
RowLayout {
anchors.top: imgDisk.bottom
anchors.topMargin: 90 * scaleFactor
anchors.horizontalCenter: parent.horizontalCenter
spacing: 40 * scaleFactor

// Previous button
Rectangle {
  Layout.preferredWidth: 50 * scaleFactor
  Layout.preferredHeight: 50 * scaleFactor
  color: "transparent"

  Text {
    id: prevIcon
    anchors.centerIn: parent
    color: secondaryColor
    font.pixelSize: 32 * scaleFactor
    text: "⏮"
    
    Behavior on scale {
      NumberAnimation { duration: 100 }
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: player.previous()
    onEntered: prevIcon.scale = 1.2
    onExited: prevIcon.scale = 1.0
  }
}

// Play/Pause button
Rectangle {
  Layout.preferredWidth: 60 * scaleFactor
  Layout.preferredHeight: 60 * scaleFactor
  color: primaryColor
  radius: width / 2

  Text {
    id: playIcon
    anchors.centerIn: parent
    color: backgroundColor
    font.pixelSize: 28 * scaleFactor
    text: player.isPlaying ? "⏸" : "▶"
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: player.togglePlaying()
    onEntered: parent.scale = 1.1
    onExited: parent.scale = 1.0
  }

  Behavior on scale {
    NumberAnimation { duration: 100 }
  }
}

// Next button
Rectangle {
  Layout.preferredWidth: 50 * scaleFactor
  Layout.preferredHeight: 50 * scaleFactor
  color: "transparent"

  Text {
    id: nextIcon
    anchors.centerIn: parent
    color: secondaryColor
    font.pixelSize: 32 * scaleFactor
    text: "⏭"
    
    Behavior on scale {
      NumberAnimation { duration: 100 }
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: player.next()
    onEntered: nextIcon.scale = 1.2
    onExited: nextIcon.scale = 1.0
  }
}

}

// Lyrics Display Section
Rectangle {
id: lyricsContainer
anchors.bottom: parent.bottom
anchors.left: parent.left
anchors.right: parent.right
anchors.margins: 20 * scaleFactor
anchors.bottomMargin: 20 * scaleFactor
height: 120 * scaleFactor
color: surfaceColor
radius: 12 * scaleFactor
opacity: 0.9

// Loading indicator
BusyIndicator {
  anchors.centerIn: parent
  visible: lyricsLoading
  running: lyricsLoading
  
  contentItem: Item {
    implicitWidth: 40
    implicitHeight: 40
    
    Rectangle {
      id: spinner
      anchors.centerIn: parent
      width: 30
      height: 30
      radius: 15
      color: "transparent"
      border.color: primaryColor
      border.width: 3
      
      Rectangle {
        width: 8
        height: 8
        radius: 4
        color: primaryColor
        anchors.horizontalCenter: parent.horizontalCenter
        y: 2
      }
      
      RotationAnimation on rotation {
        loops: Animation.Infinite
        from: 0
        to: 360
        duration: 1000
      }
    }
  }
}

ListView {
  id: lyricsListView
  anchors.fill: parent
  anchors.margins: 15 * scaleFactor
  clip: true
  visible: !lyricsLoading && lyricsLines.length > 0
  
  model: lyricsLines
  spacing: 8
  
  delegate: Text {
    width: lyricsListView.width
    color: index === currentLyricIndex ? primaryColor : textColor
    opacity: index === currentLyricIndex ? 1.0 : 0.5
    font.pointSize: index === currentLyricIndex ? 13 * scaleFactor : 11 * scaleFactor
    font.bold: index === currentLyricIndex
    horizontalAlignment: Text.AlignHCenter
    wrapMode: Text.WordWrap
    text: modelData.text
    
    Behavior on opacity {
      NumberAnimation { duration: 200 }
    }
    
    Behavior on font.pointSize {
      NumberAnimation { duration: 200 }
    }
  }
  
  // Auto-scroll to current lyric
  onCurrentIndexChanged: {
    positionViewAtIndex(currentIndex, ListView.Center)
  }
  
  Binding {
    target: lyricsListView
    property: "currentIndex"
    value: currentLyricIndex
  }
}

// No lyrics message
Text {
  anchors.centerIn: parent
  visible: !lyricsLoading && lyricsLines.length === 0
  color: textColor
  opacity: 0.5
  font.pointSize: 10 * scaleFactor
  font.italic: true
  text: "No lyrics available"
}

}

// Process for fetching lyrics via curl
Process {
id: lyricsProcess

command: ["sh", "-c", getLyricsFetchCommand()]
running: false

onExited: (exitCode, exitStatus) => {
  if (exitCode === 0) {
    parseLyrics(String(standardOutput))
  } else {
    console.log("Failed to fetch lyrics:", String(standardError))
    lyricsLines = []
    lyricsLoading = false
  }
}

}

// Helper function to format time
function formatTime(microseconds) {
if (!microseconds || microseconds <= 0) return “0:00”

let totalSeconds = Math.floor(microseconds / 1000000)
let minutes = Math.floor(totalSeconds / 60)
let seconds = totalSeconds % 60

return minutes + ":" + (seconds < 10 ? "0" : "") + seconds

}

// Fetch lyrics using LRCLIB API (free, no auth required)
function fetchLyrics() {
if (!player.trackTitle || !player.trackArtist) {
lyricsLines = []
return
}

lyricsLoading = true
lyricsLines = []
currentLyricIndex = -1

lyricsProcess.running = true

}

function getLyricsFetchCommand() {
let artist = encodeURIComponent(player.trackArtist)
let title = encodeURIComponent(player.trackTitle)
let album = player.trackAlbum ? encodeURIComponent(player.trackAlbum) : “”

let url = `https://lrclib.net/api/get?artist_name=${artist}&track_name=${title}`
if (album) {
  url += `&album_name=${album}`
}

return `curl -s "${url}"`

}

function encodeURIComponent(str) {
return String(str).replace(/ /g, ‘%20’)
.replace(/!/g, ‘%21’)
.replace(/’/g, ‘%27’)
.replace(/(/g, ‘%28’)
.replace(/)/g, ‘%29’)
.replace(/*/g, ‘%2A’)
.replace(/&/g, ‘%26’)
}

function parseLyrics(jsonString) {
lyricsLoading = false

try {
  let data = JSON.parse(jsonString)
  
  if (data.syncedLyrics) {
    // Parse LRC format with timestamps
    let lines = data.syncedLyrics.split('\n')
    let parsedLines = []
    
    for (let line of lines) {
      // Match [mm:ss.xx] timestamp format
      let match = line.match(/\[(\d+):(\d+)\.(\d+)\](.*)/)
      if (match) {
        let minutes = parseInt(match[1])
        let seconds = parseInt(match[2])
        let centiseconds = parseInt(match[3])
        let text = match[4].trim()
        
        if (text) {
          let timeInMicroseconds = ((minutes * 60 + seconds) * 1000 + centiseconds * 10) * 1000
          parsedLines.push({
            time: timeInMicroseconds,
            text: text
          })
        }
      }
    }
    
    lyricsLines = parsedLines
  } else if (data.plainLyrics) {
    // Fallback to plain lyrics without sync
    let lines = data.plainLyrics.split('\n').filter(l => l.trim())
    lyricsLines = lines.map(text => ({ time: 0, text: text }))
  } else {
    lyricsLines = []
  }
} catch (e) {
  console.log("Error parsing lyrics:", e)
  lyricsLines = []
}

}

function updateCurrentLyric() {
if (lyricsLines.length === 0) return

let currentPos = player.position
let newIndex = -1

// Find the current lyric line based on position
for (let i = 0; i < lyricsLines.length; i++) {
  if (lyricsLines[i].time <= currentPos) {
    newIndex = i
  } else {
    break
  }
}

if (newIndex !== currentLyricIndex) {
  currentLyricIndex = newIndex
}

}
}
