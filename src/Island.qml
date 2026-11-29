import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import qs.services

PanelWindow {
    id: root

    property bool expanded: false
    readonly property var player: Players.active
    readonly property bool hasTrack: !!player && (!!player.trackTitle || !!player.trackArtist)

    function timeString(seconds) {
        const value = Math.max(0, Math.floor(seconds || 0));
        return `${Math.floor(value / 60)}:${String(value % 60).padStart(2, "0")}`;
    }

    anchors { top: true; horizontalCenter: true }
    margins.top: 10
    implicitWidth: expanded ? 440 : (hasTrack ? 320 : 180)
    implicitHeight: expanded ? 178 : 58
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "cachyos-island"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Behavior on implicitWidth { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    Behavior on implicitHeight { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

    Timer {
        running: root.player?.isPlaying ?? false
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.player?.positionChanged()
    }

    Rectangle {
        anchors.fill: parent
        radius: expanded ? 25 : 29
        color: "#111116"
        border.width: 1
        border.color: "#34343d"
        clip: true

        Behavior on radius { NumberAnimation { duration: 220 } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 11

            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                radius: 11
                color: "#24242c"
                clip: true

                Image {
                    id: art
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    text: "♫"
                    color: "#c9a7ff"
                    font.pixelSize: 20
                    visible: art.status !== Image.Ready
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    text: root.hasTrack ? (root.player.trackTitle || "Spotify") : "Spotify bereit"
                    color: "white"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: root.hasTrack ? (root.player.trackArtist || "") : "Keine Wiedergabe"
                    color: "#aaaab5"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }

            Text {
                text: root.player?.isPlaying ? "Ⅱ" : "▶"
                color: "white"
                font.pixelSize: 17
                Layout.preferredWidth: 30
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                MouseArea {
                    anchors.fill: parent
                    enabled: root.player?.canTogglePlaying ?? false
                    onClicked: root.player.togglePlaying()
                }
            }
        }

        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.bottomMargin: 34
            visible: root.expanded
            spacing: 13

            Text {
                text: "⏮"
                color: "#dddde5"
                font.pixelSize: 17
                MouseArea { anchors.fill: parent; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
            }
            Rectangle {
                Layout.fillWidth: true
                height: 4
                radius: 2
                color: "#41414b"
                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, (root.player?.position ?? 0) / Math.max(1, root.player?.length ?? 1)))
                    height: parent.height
                    radius: 2
                    color: "#c9a7ff"
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: root.player?.canSeek ?? false
                    onClicked: mouse => {
                        const p = root.player;
                        if (p?.canSeek && p.positionSupported)
                            p.position = Math.max(0, Math.min(1, mouse.x / width)) * p.length;
                    }
                }
            }
            Text {
                text: "⏭"
                color: "#dddde5"
                font.pixelSize: 17
                MouseArea { anchors.fill: parent; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
            }
        }

        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.bottomMargin: 10
            visible: root.expanded

            Text { text: root.timeString(root.player?.position ?? 0); color: "#aaaab5"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            Text { text: root.timeString(root.player?.length ?? 0); color: "#aaaab5"; font.pixelSize: 10 }
            Text {
                text: "⤢"
                color: root.player?.shuffle ? "#c9a7ff" : "#aaaab5"
                font.pixelSize: 15
                Layout.leftMargin: 8
                MouseArea {
                    anchors.fill: parent
                    enabled: root.player?.shuffleSupported ?? false
                    onClicked: root.player.shuffle = !root.player.shuffle
                }
            }
            Text {
                text: "↻"
                color: (root.player?.loopState ?? MprisLoopState.None) === MprisLoopState.None ? "#aaaab5" : "#c9a7ff"
                font.pixelSize: 15
                Layout.leftMargin: 6
                MouseArea {
                    anchors.fill: parent
                    enabled: root.player?.loopSupported ?? false
                    onClicked: {
                        const p = root.player;
                        if (p.loopState === MprisLoopState.None)
                            p.loopState = MprisLoopState.Track;
                        else if (p.loopState === MprisLoopState.Track)
                            p.loopState = MprisLoopState.Playlist;
                        else
                            p.loopState = MprisLoopState.None;
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: -1
            onClicked: root.expanded = !root.expanded
        }
    }
}
