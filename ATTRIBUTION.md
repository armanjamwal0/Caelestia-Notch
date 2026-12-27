# Attribution and changes

Caelestia-Notch is an unofficial derivative under GNU GPL version 3. See LICENSE. Original authors and contributors retain their copyrights.

* [Novae Shell](https://github.com/novae-dots/shell/tree/eba36d185fc1be63c21cf7ba7595e370237d11c3) by the Novae and Caelestia contributors supplied modules/notch, NotchIsland, Players, CountdownTimer, Stopwatch, Privacy, Shelf, ShelfTile, Anim, CAnim, CircularProgress, the download watcher, VisualiserBars, WavyLine, Blobs and their shaders. Tokens and settings come from Config, geometry from drawers/ContentWindow and the recording time format from Recording.
* [Novae plugins](https://github.com/novae-dots/plugins/tree/8a4d4555b55a9917aa3fa92539e8068c24eb59d2/plugins/builds) supplied Builds.qml and Bubble.qml (here BuildBubble.qml), GPLv3.
* [Caelestia Shell](https://github.com/caelestia-dots/shell/tree/be1da29ae4552cb01531c9ceb5ccc488413367a8) by the Caelestia developers is the base project and compatibility reference.
* Google Sans Flex is included unchanged from Novae with its own [SIL Open Font License](assets/google-sans-flex/LICENSE).

Changes made December 27, 2026 include isolating native code in NotchCore, replacing attached config, style, translation and service imports, removing the library player, authentication session and global shortcuts, adapting the build watcher to local state, using a dedicated layer surface and mask, changing workspace refresh, gating native download monitoring, adapting timer actions and recording controls, and adding local IPC, configuration, CLI, optional host bridge and tests. See FEATURE_PARITY.md and docs/DEPENDENCIES.md for integration limits.

On December 28, 2026, the TimerPane, TimerView, TimerDial and StopwatchView components from Novae modules/notifpopout at the same revision were adapted for a click-open panel. The two timer tabs use local controls and omit the separate alarm service.

The December 28 update also adapts MPRIS actions from Novae modules/dashboard/media/Details.qml and MediaSource.qml into a click-open player. The native Downloads service now retires idle part files, monitors resumes, preserves sparse file totals and resets speed sampling on truncation.

The December 28 desktop integration update adds a right-click toggle for the shelf, individual tile removal by right-click, and a dashboard hover handoff through Caelestia’s drawers IPC.

The December 28 visualizer update extends Novae’s VisualiserBars renderer with a dotted style, click switching and direct sampling of quiet CAVA levels. The original mirrored bars remain selectable.

Additional local changes on December 28 extend the player service with manual MPRIS selection, join playback and timer controls to the existing blob renderer, show temporary UPower and Bluetooth events, and allow an explicit shelf request over fullscreen. The launcher entry invokes the existing shelf IPC.

The expanded panel update adds a shared tab strip, a local LRC reader, a Bluetooth and laptop battery view, file grid and copy action. It reuses the adapted Novae artwork, file tiles and power indicator components.

The radial album visualizer adapts the layout of Caelestia’s modules/dashboard/media/CoverVisualiser.qml for the local cover mask and shared CAVA stream. The panel header uses a battery meter with UPower charge state.
