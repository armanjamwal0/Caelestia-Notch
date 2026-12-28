# Feature parity

Status applies to this port, not upstream. An automated state test does not establish visual or hardware parity. See [test procedures](docs/TESTING.md) and [source provenance](ATTRIBUTION.md).

| Feature | Status | Evidence or remaining difference |
|---|---|---|
| Clock, date and standing pill | Implemented and tested | Rendered in the Qt test window. Localized 12-hour and 24-hour variants still need cross-locale comparison. |
| Clock visibility and compact setting | Implemented but untested | Upstream bindings and JSON settings. |
| Blended background, rounded shoulders, spring deformation, shadow | Partially implemented | Upstream Blobs, shaders and bubble-width calculations. A Wayland capture showed rounded lower corners and connected top shoulders. A separate layer and edge shape stand in for the host frame. No frame-by-frame demo comparison. |
| Bubble growth, hover, collapse, activity crossfade, tuck and restore | Partially implemented | Upstream QML. Tuck state, priority, timeout, reset and simultaneous activities tested. Pointer paths need manual testing. |
| MPRIS, Spotify and browser media, track metadata, compact mode and title transitions | Implemented but untested | Extracted Players logic including paused browser expiry. A live player supplied artwork in a Wayland capture. Track changes, player selection and browser expiry still need verification. |
| Player switching and joined controls | Partially implemented | QtTest exercised cycle and Auto with test sources. KDE Connect requires a player exposed over MPRIS. Shader joins need visual review across displays. |
| Charger and Bluetooth connection indicators | Partially implemented | Offscreen tests exercised event handling and expiry. Physical transitions still need verification. |
| Album artwork, visualizer and battery controls | Partially implemented | Native dots and bars, switching and pause tested offscreen. Live CAVA frames verified separately. Full playback on hardware and rotating artwork fidelity remain unverified. |
| Home preview, pinning and download list (port additions) | Implemented and tested | Qt pointer tests cover hover, pin, navigation and leave. Wayland sample render with media. Physical compositor focus transitions still need manual verification. |
| Expanded Music, Timer, Files and Devices tabs | Partially implemented | All four rendered at 1.2 scale. Live music metadata and UPower confirmed. Timestamped lyrics use local files. Bluetooth hardware and external file pasting need verification. |
| Artwork playback panel | Partially implemented | QtTest checked previous, next, play, seek, shuffle, repeat and disabled controls against a local test double. Real player behavior depends on MPRIS capabilities. |
| Internal library player and dashboard media tab | Blocked by an upstream dependency | No shared local player or tab-selection interface. Compact hover uses the current Pill.qml title expansion. |
| Countdown, stopwatch, elapsed time and simultaneous progress rings | Implemented and tested | IPC and state tests with both running, rendered rings and reset. Alarm output and laps need manual verification. |
| Host timer panel and recording panel actions | Partially implemented | Clicking the clock or an activity ring opens the extracted Novae timer and stopwatch tabs below the notch. The host sidebar stays independent. Recording uses the host utilities drawer when available. |
| Browser download hiding and cancellation | Partially implemented | Window visibility tested offscreen. Optional extension cancelled a disposable download in an isolated Brave profile. Other browsers and private sessions are unverified or unsupported. |
| Command downloads, browser metadata and Fedora updates | Partially implemented | Local curl transfer verified on the installed notch. Browser metadata, DNF5 and PackageKit tested with fixtures. Live package updates and individual browser versions still need verification. |
| Browser downloads, rate, known and unknown totals, completion | Partially implemented | Tested idle filtering, resume, speed calculation, concurrent transfers, sparse-file progress and completion by renaming temporary files. Live browser coverage remains unverified. |
| Steam manifests and libraries | Implemented but untested | Uses the upstream native watcher with enable and disable gating. |
| Recording status, elapsed time, pause and stop | Partially implemented | One local GPU Screen Recorder file session. Cannot detect external pause state. No live recording test. |
| Shelf model and persistence | Implemented and tested | Multi-path add and clear passed offscreen. A real path survived reload and restart on Wayland. |
| Wayland file drag in, out and hover | Partially implemented | Upstream ShelfTile and ShelfSegment, copy only. Drop requires a visible surface or explicit peek. Shelf toggle and individual right-click removal tested offscreen. Cross-application interaction unverified. |
| Notifications, app icons, filters, duration, priority and restoration | Partially implemented | Offscreen filtering, replacement, expiry and priority tested. Optional host bridge and real app icons untested. |
| Notification daemon in standalone mode | Unsupported in standalone mode | No competing D-Bus server. |
| Mic and camera start and stop, app names | Partially implemented | Original PipeWire and inotify logic. Privacy content tested via service invocation. Device events and permissions unverified. |
| Caps Lock and Num Lock | Partially implemented | Lock activity tested. Local LED observation replaces host keybindings. Hardware or hotplug differences can affect events. |
| Authentication inside the island | Blocked by an upstream dependency | Requires owning the Polkit session. Existing agent remains responsible. No password handling. |
| Plugin bubbles and GitHub watcher | Partially implemented | Original registry-facing bubble and GitHub service loaded in isolation. No live builds or external plugin loader. |
| Caelestia colour, typography and bar insets | Partially implemented | Reads theme, configuration and per-output reserved space. Existing bar widgets are unchanged. |
| Empty, tiled, floating, fullscreen and multiple screens | Partially implemented | Original socket logic adapted for event updates. Full workspace transition matrix and multiple outputs unverified. |
| Horizontal and vertical bar morph | Partially implemented | Top and side layouts supported. Cannot animate Caelestia's frame or move host widgets. Bottom bars keep a separate top notch. |
| Dashboard and launcher suppression | Partially implemented | Dashboard hover uses Caelestia IPC. Full per-screen state and launcher suppression require the optional bridge. Existing sidebar and launcher remain host-owned. |
| Standalone entry and fractional scaling | Implemented and tested | Launched on one Fedora Wayland output at 1.2 scale. Other scale factors and precise input boundaries need review. |
| Configuration and reload | Partially implemented | Defaults from NotchConfig and battery preferences. Live enabled changes passed on Wayland. Disable and re-enable state transitions passed offscreen. No Nexus UI, showPolkit is inert. |
| Per-user installation, reinstall, doctor, removal and XDG autostart file | Implemented and tested | Temporary home installation test including rollback. |
| Hyprland systemd login startup | Partially implemented | Unit validation and simulated enable/disable tested. Full logout and login pending. |
| System-wide install and update | Implemented but untested | No system writes or remote updates performed. |
| CLI lifecycle | Implemented and tested | Start, duplicate prevention, status, reload, restart, live JSON change, toggle off and scoped shutdown passed on Wayland. |
| Performance and animation fidelity | Partially implemented | Visibility and power gating implemented. A short standalone sample is recorded in docs/TESTING.md. No sustained frame-time or GPU benchmark. |
