pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import NotchCore
import qs.components
import qs.services

ColumnLayout {
    id: root
    signal chosen(int mode)
    spacing: 12
    readonly property var player: Config.notch.showMusic ? Players.recentPlayer : null
    readonly property int connected: Bluetooth.devices.values.filter(d => d.connected).length

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: 116
        spacing: 12
        CoverSpectrum {
            Layout.preferredWidth: 88
            Layout.preferredHeight: 88
            source: Players.artwork
            playing: !!root.player?.isPlaying
            visible: !!root.player && root.width >= 440
            TapHandler { onTapped: root.chosen(2) }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 4
            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.player?.trackTitle || root.player?.identity || Time.hourStr + ":" + Time.minuteStr + (Time.twelveHourClock ? " " + Time.amPmStr : "")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                horizontalAlignment: root.player ? Text.AlignLeft : Text.AlignHCenter
                font: Tokens.face(root.player ? 13 : 28, Font.DemiBold)
                color: Colours.palette.onSurface
            }
            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.player ? root.player.trackArtist || root.player.identity : Time.format("dddd, d MMMM")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                horizontalAlignment: root.player ? Text.AlignLeft : Text.AlignHCenter
                font: Tokens.font.label.small
                color: Colours.palette.onSurfaceVariant
            }
            RowLayout {
                visible: !!root.player
                Layout.alignment: Qt.AlignLeft
                spacing: 8
                IconButton {
                    icon: "skip_previous"
                    enabled: !!root.player?.canGoPrevious
                    opacity: enabled ? 1 : 0.4
                    padding: 8
                    onClicked: root.player.previous()
                }
                IconButton {
                    icon: root.player?.isPlaying ? "pause" : "play_arrow"
                    enabled: !!root.player?.canTogglePlaying
                    padding: 8
                    onClicked: root.player.togglePlaying()
                }
                IconButton {
                    icon: "skip_next"
                    enabled: !!root.player?.canGoNext
                    opacity: enabled ? 1 : 0.4
                    padding: 8
                    onClicked: root.player.next()
                }
            }
        }
        Rectangle {
            visible: week.visible
            Layout.preferredWidth: 1
            Layout.preferredHeight: 86
            color: Qt.alpha(Colours.palette.outlineVariant, 0.6)
        }
        Column {
            id: week
            visible: root.width >= 410
            Layout.preferredWidth: 211
            spacing: 10
            Text {
                text: Time.format("MMMM yyyy")
                font: Tokens.face(11, Font.DemiBold)
                color: Colours.palette.onSurface
            }
            Row {
                spacing: 1
                Repeater {
                    model: 7
                    Rectangle {
                        id: day
                        required property int index
                        readonly property date date: {
                            const now = Time.date;
                            return new Date(now.getFullYear(), now.getMonth(), now.getDate() + index - 3, 12);
                        }
                        width: 29
                        height: 52
                        radius: 14
                        color: index === 3 ? Colours.palette.primaryContainer : "transparent"
                        Column {
                            anchors.centerIn: parent
                            spacing: 2
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Qt.formatDate(day.date, "ddd").slice(0, 2)
                                font: Tokens.face(8)
                                color: day.index === 3 ? Colours.palette.onPrimaryContainer : Colours.palette.onSurfaceVariant
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: day.date.getDate()
                                font: Tokens.face(10, Font.DemiBold)
                                color: day.index === 3 ? Colours.palette.onPrimaryContainer : Colours.palette.onSurface
                            }
                        }
                    }
                }
            }
        }
    }
    GridLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 4
        rowSpacing: 8
        columnSpacing: 8
        Tile {
            mode: Config.notch.showTimer ? 0 : 1
            glyph: Config.notch.showTimer ? "timer" : "av_timer"
            label: Config.notch.showTimer ? (CountdownTimer.active ? CountdownTimer.display : qsTr("Timer"))
                                         : (Stopwatch.active ? Stopwatch.shortDisplay : qsTr("Stopwatch"))
        }
        Tile {
            mode: 6
            glyph: "download"
            label: Transfers.count ? qsTr("%1 active").arg(Transfers.count) : qsTr("Downloads")
        }
        Tile {
            mode: 3
            glyph: "folder_open"
            label: Shelf.count ? qsTr("Files · %1").arg(Shelf.count) : qsTr("Files")
        }
        Tile {
            mode: 4
            glyph: "headphones"
            label: root.connected ? qsTr("Devices · %1").arg(root.connected) : qsTr("Devices")
        }
    }
    component Tile: Rectangle {
        id: tile
        required property int mode
        required property string glyph
        required property string label
        objectName: "shortcut" + mode
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        implicitHeight: 82
        radius: 18
        color: Qt.alpha(Colours.palette.surfaceContainerHighest, 0.72)
        Column {
            anchors.centerIn: parent
            width: parent.width - 8
            spacing: 6
            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.glyph
                color: Colours.palette.primary
                fontStyle: Tokens.icon(24)
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: tile.label
                elide: Text.ElideRight
                font: Tokens.font.label.small
                color: Colours.palette.onSurface
            }
        }
        StateLayer {
            radius: tile.radius
            color: Colours.palette.primary
            onClicked: root.chosen(tile.mode)
        }
    }

}
