// Playback controls adapted from Novae modules/dashboard/media/Details.qml
// and MediaSource.qml, scoped to the MPRIS player shown on the pill.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.components
import qs.services

ColumnLayout {
    id: root
    required property var player
    spacing: Tokens.spacing.small
    readonly property bool wide: width >= 460
    readonly property bool timed: !!player?.positionSupported && player.length > 0
    readonly property real fraction: timed ? Math.min(1, Math.max(0, player.position / player.length)) : 0

    function cycleLoop() {
        const state = player.loopState;
        player.loopState = state === MprisLoopState.None ? MprisLoopState.Track : state === MprisLoopState.Track ? MprisLoopState.Playlist : MprisLoopState.None;
    }
    function formatTime(value) {
        const s = Math.max(0, Math.floor(value));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }
    Timer {
        interval: lyrics.visible ? 250 : 1000
        running: root.visible && (root.timed || lyrics.visible) && !!root.player?.isPlaying
        repeat: true
        onTriggered: root.player?.positionChanged()
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.large
        CoverSpectrum {
            playing: !!root.player?.isPlaying
            visible: root.wide
            Layout.preferredWidth: 166
            Layout.preferredHeight: 166
            source: Players.artwork
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small
            RowLayout {
                Layout.fillWidth: true
                CoverSpectrum {
                    playing: !!root.player?.isPlaying
                    visible: !root.wide
                    Layout.preferredWidth: 78
                    Layout.preferredHeight: 78
                    source: Players.artwork
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        Layout.fillWidth: true
                        visible: !picker.visible
                        text: Players.getIdentity(root.player)
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font: Tokens.font.label.small
                        color: Colours.palette.primary
                    }
                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: root.player?.trackTitle || root.player?.identity || ""
                        color: Colours.palette.onSurface
                        font: Tokens.font.title.small
                    }
                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: root.player?.trackArtist || root.player?.identity || ""
                        color: Colours.palette.onSurfaceVariant
                        font: Tokens.font.label.medium
                    }
                }
                IconButton {
                    visible: lyrics.available
                    icon: "lyrics"
                    padding: Tokens.padding.small
                    onClicked: lyrics.opened = !lyrics.opened
                }
            }
            PlayerPicker {
                id: picker
                Layout.fillWidth: true
                visible: sources.length > 1 || pinned
                sources: Players.mediaPlayers
                current: root.player
                pinned: !!Players.pinned
                onSelected: source => Players.pick(source)
            }
            RowLayout {
                visible: root.timed
                Layout.fillWidth: true
                Text {
                    text: root.formatTime(root.player?.position ?? 0)
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.label.small
                }
                Item {
                    id: track
                    Layout.fillWidth: true
                    implicitHeight: 24
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 5
                        radius: height / 2
                        color: Colours.palette.surfaceContainerHighest
                        Rectangle {
                            width: parent.width * root.fraction
                            height: parent.height
                            radius: parent.radius
                            color: Colours.palette.primary
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !!root.player?.canSeek
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => root.player.position = root.player.length * mouse.x / width
                    }
                }
                Text {
                    text: "−" + root.formatTime((root.player?.length ?? 0) - (root.player?.position ?? 0))
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.label.small
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.extraSmall
                TransportButton {
                    icon: "shuffle"
                    enabled: !!root.player?.shuffleSupported
                    selected: !!root.player?.shuffle
                    onClicked: root.player.shuffle = !root.player.shuffle
                }
                TransportButton {
                    icon: "skip_previous"
                    enabled: !!root.player?.canGoPrevious
                    onClicked: root.player.previous()
                }
                TransportButton {
                    Layout.fillWidth: true
                    icon: root.player?.isPlaying ? "pause" : "play_arrow"
                    enabled: !!root.player?.canTogglePlaying
                    selected: !!root.player?.isPlaying
                    onClicked: root.player.togglePlaying()
                }
                TransportButton {
                    icon: "skip_next"
                    enabled: !!root.player?.canGoNext
                    onClicked: root.player.next()
                }
                TransportButton {
                    icon: root.player?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                    enabled: !!root.player?.loopSupported
                    selected: enabled && root.player.loopState !== MprisLoopState.None
                    onClicked: root.cycleLoop()
                }
            }
        }
    }
    component TransportButton: Rectangle {
        id: control
        property alias icon: glyph.text
        property bool selected: false
        signal clicked
        implicitWidth: 48
        implicitHeight: 48
        radius: height / 2
        opacity: enabled ? 1 : 0.35
        color: selected ? Colours.palette.primary : Colours.palette.secondaryContainer
        MaterialIcon {
            id: glyph
            anchors.centerIn: parent
            color: control.selected ? Colours.palette.onPrimary : Colours.palette.onSecondaryContainer
            fontStyle: Tokens.icon(24)
        }
        StateLayer {
            color: glyph.color
            onClicked: control.clicked()
        }
    }
    LyricsView {
        id: lyrics
        Layout.fillWidth: true
        player: root.player
    }
}
