pragma Singleton

import QtQml
import NotchCore
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Io

Singleton {
    id: root

    readonly property list<MprisPlayer> list: Mpris.players.values

    // Some players stay registered with nothing loaded at all, or with the placeholders below where
    // a field should be. Neither is a track, so they are not counted as media anywhere (the notch,
    // the media tab and the widgets otherwise showed them as "Unknown title"/"Unknown artist" with
    // a 0:00 out of 0:00 bar).
    readonly property list<string> metaPlaceholders: ["unknown", "unknown title", "unknown artist", "unknown album", "unknown track", "untitled", "no title"]

    // Only the players with something to show, both for picking what is displayed and for the
    // selector that offers what can be picked
    readonly property list<MprisPlayer> mediaPlayers: list.filter(p => root.hasMedia(p))

    // Explicit selection owns both the pill and transport until Auto or removal.
    readonly property MprisPlayer active: pinned && mediaPlayers.includes(pinned) ? pinned
        : props.manualActive?.isPlaying && mediaPlayers.includes(props.manualActive) ? props.manualActive
        : mediaPlayers.find(p => p.isPlaying) ?? (mediaPlayers.includes(rememberedPlayer) ? rememberedPlayer : null)
        ?? mediaPlayers.find(p => getIdentity(p) === (Config.desktop.services?.defaultPlayer ?? "Spotify")) ?? mediaPlayers[0] ?? null
    onMediaPlayersChanged: if (pinned && !mediaPlayers.includes(pinned))
        pinned = null

    property alias manualActive: props.manualActive

    // Dedup key for progressive metadata (e.g. mpv-mpris/yt-dlp player fills title then artist later).
    property string lastTrackKey: ""

    // NOTE(fork): a browser playing a video is not a media player the way Spotify or the in-shell
    // one is - what it leaves paused is usually a tab the user has moved on from - so the notch
    // drops its track a few seconds after it stops rather than keeping it as long as a player's.
    // Only the notch goes by this: the media tab and the widgets still show it
    readonly property int browserDropDelay: 15000
    // Matched against the identity a player reports, so a fork of one of these counts too
    readonly property list<string> browserPlayers: ["firefox", "mozilla", "chromium", "chrome", "brave", "edge", "msedge", "vivaldi", "opera", "thorium", "librewolf", "waterfox", "zen", "epiphany", "falkon", "qutebrowser"]
    // The browser once it has been paused long enough that the notch should stop showing it. Kept
    // as the player itself rather than a flag, so another player taking over, or that browser
    // playing again, starts afresh
    property MprisPlayer browserDropped: null

    // Fired once per unique track (deduped per track below), e.g. the notch
    // uses this to trigger its own transient display of what's playing.
    signal trackChanged(title: string, artist: string)

    // Fired when the active player was switched automatically to whatever started playing, so that
    // views which can also show the in-shell player know to come back to the MPRIS one
    signal autoSwitched(player: MprisPlayer)

    property MprisPlayer pinned

    // NOTE(fork): the last player that was actually playing, kept for a while after it pauses so
    // the notch and widgets do not lose what they were showing the moment playback stops - only
    // while the app behind it is still open. A real playing player always wins over this.
    property MprisPlayer rememberedPlayer: null
    readonly property MprisPlayer recentPlayer: active
    // When the remembered player last started playing, so the notch can tell whether this or
    // the local player (Music.lastPlayedAt) was more recently the one actually making sound
    property real rememberedAt: 0

    function isBrowser(player: MprisPlayer): bool {
        if (!player)
            return false;
        const identity = root.getIdentity(player).toLowerCase();
        return root.browserPlayers.some(name => identity.includes(name));
    }

    // Whether a metadata field says anything, rather than being empty or one of the placeholders
    // some players report in its place
    function hasMeta(value: string): bool {
        const text = (value ?? "").trim().toLowerCase();
        return text !== "" && !root.metaPlaceholders.includes(text);
    }

    // A player with neither a title nor an artist has no track to show, however it is playing -
    // without this it turned up as "Unknown title"/"Unknown artist" and a 0:00 out of 0:00 bar
    function hasMedia(player: MprisPlayer): bool {
        if (!player)
            return false;
        return player.isPlaying || root.hasMeta(player.trackTitle) || root.hasMeta(player.trackArtist);
    }

    function markPlaying(player: MprisPlayer): void {
        root.rememberedPlayer = player;
        root.rememberedAt = Date.now();
        rememberTimer.stop();
        dropTimer.stop();
        root.browserDropped = null;
    }

    function markStopped(player: MprisPlayer): void {
        if (root.rememberedPlayer === player)
            rememberTimer.restart();
        if (root.isBrowser(player))
            dropTimer.restart();
    }

    // The remembered player's own app closing (it drops out of Mpris.players) clears it early
    // rather than waiting out the timer for a player that is no longer there to resume
    onListChanged: {
        if (root.rememberedPlayer && !list.includes(root.rememberedPlayer)) {
            root.rememberedPlayer = null;
            rememberTimer.stop();
        }
    }

    Timer {
        id: rememberTimer

        interval: 5 * 60 * 1000
        onTriggered: root.rememberedPlayer = null
    }

    // NOTE(fork): the browser, a few seconds after it stopped - if it is still the one the notch
    // remembers and is still not playing then (a pause, a new tab, or another player taking over
    // in the meantime all leave it alone)
    Timer {
        id: dropTimer

        interval: root.browserDropDelay
        onTriggered: {
            const player = root.rememberedPlayer;
            root.browserDropped = player && player !== pinned && root.isBrowser(player) && !player.isPlaying ? player : null;
        }
    }

    function pick(player: MprisPlayer): void {
        pinned = player;
        if (player)
            browserDropped = null;
        else
            props.manualActive = null;
    }

    function followPlayback(player: MprisPlayer): void {
        if (!player)
            return;

        if (pinned)
            return;

        if (player.isPlaying) {
            if (root.active !== player || props.manualActive !== player) {
                props.manualActive = player;
                root.autoSwitched(player);
            }
        } else if (player === root.active) {
            const other = list.find(p => p !== player && p.isPlaying);
            if (other) {
                props.manualActive = other;
                root.autoSwitched(other);
            }
        }
    }

    function getIdentity(player: var): string {
        if (!player)
            return "";
        const aliases = Config.desktop.services?.playerAliases ?? [
            {
                from: "com.github.th_ch.youtube_music",
                to: "YT Music"
            }
        ];
        const alias = Array.isArray(aliases) ? aliases.find(a => a.from === player.identity) : null;
        const identity = alias?.to || player.identity || player.desktopEntry || player.dbusName || "";
        return (player.dbusName ?? "").toLowerCase().includes("kdeconnect") && !identity.toLowerCase().includes("kde connect") ? "KDE Connect · " + identity : identity;
    }

    // One artwork source for every cover and the expanded background.
    // Coalesce metadata changes and also handle players that rewrite one file.
    readonly property string artUrl: getArtUrl(recentPlayer)
    property string artwork: ""
    onArtUrlChanged: Qt.callLater(refreshArtwork)
    function refreshArtwork(): void {
        artwork = artUrl;
    }
    function refreshTrackArt(): void {
        if (artwork === artUrl && (artUrl.startsWith("file:") || artUrl.startsWith("/")))
            artwork = "";
        Qt.callLater(refreshArtwork);
    }
    onRecentPlayerChanged: Qt.callLater(refreshTrackArt)

    function getArtUrl(player: MprisPlayer): string {
        if (!player)
            return "";
        if (player.trackArtUrl)
            return player.trackArtUrl;

        const url = player.metadata["xesam:url"] ?? "";
        if (url.startsWith("https://www.youtube.com/watch")) {
            // Fallback for youtube
            const id = url.match(/[?&]v=([\w-]{11})/)?.[1];
            return id ? `https://img.youtube.com/vi/${id}/hqdefault.jpg` : "";
        }
        return "";
    }

    // Quickshell only emits postTrackChanged when trackid/url/title change, so late
    // artist updates (common with mpv-mpris + yt-dlp player) never retrigger it. Watch
    // title/artist too and fire trackChanged once both are usable, deduped per track.
    function maybeNotifyTrackChanged(): void {
        const player = root.active;
        if (!player)
            return;

        const title = player.trackTitle ?? "";
        const artist = player.trackArtist ?? "";
        if (!title || !artist)
            return;

        const key = `${getIdentity(player)}\0${player.uniqueId}\0${title}\0${artist}`;
        if (key === lastTrackKey)
            return;

        lastTrackKey = key;
        root.trackChanged(title, artist);
    }

    onActiveChanged: lastTrackKey = ""

    Connections {
        function onPostTrackChanged(): void {
            Qt.callLater(root.refreshTrackArt);
            root.maybeNotifyTrackChanged();
        }

        function onTrackTitleChanged(): void {
            root.maybeNotifyTrackChanged();
        }

        function onTrackArtistChanged(): void {
            root.maybeNotifyTrackChanged();
        }

        target: root.active
    }

    Instantiator {
        model: root.list

        Connections {
            required property MprisPlayer modelData

            function onIsPlayingChanged(): void {
                root.followPlayback(target);
                if (target.isPlaying)
                    root.markPlaying(target);
                else
                    root.markStopped(target);
            }

            target: modelData
        }
    }

    PersistentProperties {
        id: props

        property MprisPlayer manualActive

        reloadableId: "players"
    }

    // qmllint disable unresolved-type
}
