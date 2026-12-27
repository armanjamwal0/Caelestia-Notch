import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.modules.notch

ShellRoot {
    Window {
        width: 420
        height: 360
        visible: true
        TestEvent {
            id: input
        }
        FileView {
            id: report
            path: Quickshell.env("XDG_STATE_HOME") + "/caelestia-notch/report"
            printErrors: false
        }
        // Local test double only. Never send test commands to the desktop player.
        QtObject {
            id: testPlayer
            property string trackTitle: "Title"
            property string trackArtist: "Artist"
            property bool isPlaying: false
            property bool canTogglePlaying: true
            property bool canGoNext: true
            property bool canGoPrevious: true
            property bool canSeek: true
            property bool shuffleSupported: true
            property bool shuffle: false
            property bool loopSupported: true
            property int loopState: MprisLoopState.None
            property bool positionSupported: true
            property real position: 10
            property real length: 180
            property int index: 0
            function togglePlaying() {
                isPlaying = !isPlaying;
            }
            function next() {
                index++;
            }
            function previous() {
                index--;
            }
        }
        PlayerPicker {
            id: selector
            y: 270
            width: 308
            sources: [{identity:"Spotify"}, {identity:"Brave"}, {identity:"Phone",dbusName:"org.mpris.MediaPlayer2.kdeconnect"}]
            current: sources[0]
            pinned: false
            onSelected: source => {
                pinned = !!source;
                current = source || sources[0];
            }
        }
        MediaPane {
            id: panel
            width: 308
            player: testPlayer
        }
        Timer {
            interval: 500
            running: true
            function click(x) {
                input.mouseClick(panel, x, panel.height - 24, Qt.LeftButton, Qt.NoModifier, 10);
            }
            function verify(ok, description) {
                if (!ok) {
                    console.error("Failed assertion", description);
                    Qt.quit();
                    throw Error(description);
                }
            }
            onTriggered: {
                click(24);
                click(76);
                verify(testPlayer.index === -1 && testPlayer.shuffle, "previous and shuffle");
                click(154);
                click(232);
                click(284);
                verify(testPlayer.isPlaying && testPlayer.index === 0 && testPlayer.loopState === MprisLoopState.Track, "play, next and repeat");
                input.mouseClick(panel, 154, panel.height - 68, Qt.LeftButton, Qt.NoModifier, 10);
                verify(testPlayer.position > 80 && testPlayer.position < 100, "seek");
                testPlayer.canGoNext = false;
                click(232);
                verify(testPlayer.index === 0, "disabled control");
                input.mouseClick(selector, 14, selector.height / 2, Qt.LeftButton, Qt.NoModifier, 10);
                verify(selector.current.identity === "Phone" && selector.pinned, "wrap to phone");
                selector.cycle(-1);
                verify(selector.current.identity === "Brave", "browser selection");
                input.mouseClick(selector, selector.width - 20, selector.height / 2, Qt.LeftButton, Qt.NoModifier, 10);
                verify(!selector.pinned && selector.current.identity === "Spotify", "restore automatic source");
                report.setText("pass");
                finish.start();
            }
        }
        Timer {
            id: finish
            interval: 200
            onTriggered: Qt.quit()
        }
    }
}
