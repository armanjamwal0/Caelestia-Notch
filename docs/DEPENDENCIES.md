# Extraction map

See the [recursive source comparison](CLOSURE.md) for the per-file dependency graph.
Inspected Novae eba36d185fc1be63c21cf7ba7595e370237d11c3 and Caelestia be1da29ae4552cb01531c9ceb5ccc488413367a8, plus the installed Fedora shell. Paths below are relative to the respective shell trees.

| Consumer | Dependency chain | Boundary |
|---|---|---|
| drawers/Panels, ContentWindow, Regions, Interactions | notch/Wrapper → ShellState, ScreenState, Hyprland monitor/client sockets, bar entries/insets, DockPrefs, PanelBg and shared blob renderer | Novae layout and mask additions. Host separately with layer shell, local shape and input region. Stock bar and dashboard live in another engine. |
| Wrapper → Pill, Bubble, PluginBubbles | Players → Mpris, Music → internal library, Audio → libcava, PowerSaving, Time, Units, CoverArt and Components/visualiserbars | MPRIS and audio concepts shared. Use Quickshell MPRIS and cava process. Internal music library and plugin runtime belong to Novae. |
| Wrapper → DownloadSegment | Services/downloads → Qt Core filesystem watcher, XDG downloads, Steam VDF/ACF, stat | Novae native singleton, independently buildable |
| RecordingSegment | Recording → Recorder → libcaelestia record state and CLI | Recorder exists in both. No shared QML object. |
| TimerSegment, StopwatchSegment | CountdownTimer, Stopwatch → wall clock, utilities/sidebar controls, alerts | Local timers, split times and progress, IPC control |
| ShelfSegment → ShelfTile | Shelf → Paths, Images, file, JSON FileView, Qt drag and drop | Novae, isolate storage and allow copy only |
| NotchIsland → LockPill, PrivacyPill, NotifPill | Hypr keyboard, Privacy → PipeWire and video device watches, Notifs → NotifData and popup store | Stock notification daemon has its own store. Never take the bus name. |
| polkit/Polkit | auth geometry → NotchIsland and ContentWindow, agent session | Keep existing agent outside process |
| All segments | Config/notchconfig.hpp, generalconfig.hpp, appearanceconfig, anim, Tokens, Scheme, Tr, Strings, StyledText/Rect, MaterialIcon, StateLayer, IconButton, CircularProgress, Anim/CAnim | Fork-specific settings and attached Qt types. Provide local presentation helpers. No dependency on installed Caelestia plugin ABI. |
| PluginBubbles | Plugins.activities → loaded bubble URL and plugin context → external plugin service | No arbitrary external QML loading via IPC |

## Static symbol inventory

Qualified references include optional paths and comments. Runtime-loaded plugins and external programs are outside this static inventory.

### modules/notch/Bubble.qml 

 Anim, Anim.DefaultEffects, Anim.DefaultSpatial, Caelestia.Config, Config.notch.collapseDelay, Config.notch.hoverExpandDelay, ContentWindow.qml, HoverHandler, Item, Timer, Tokens.spacing.small

### modules/notch/DownloadSegment.qml 

 Animation.Infinite, Binding, Bubble.qml, Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, Caelestia.Services, CircularProgress, Colours.palette.onPrimary, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.outlineVariant, Colours.palette.primary, ColumnLayout, Downloads.busy, Downloads.count, Downloads.primary, IconButton, IconButton.Text, Item, Layout.alignment, Layout.maximumWidth, Layout.rightMargin, LayoutMirroring.childrenInherit, LayoutMirroring.enabled, MaterialIcon, Math.max, Math.min, Math.round, Pill.qml, PowerSaving.animations, Qt.AlignVCenter, Qt.alpha, QtQuick.Layouts, RowLayout, Strings.bytes, Strings.percentOne, StyledRect, StyledText, Text.AlignHCenter, Text.ElideRight, Text.Fit, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.label.small, Tokens.padding.extraSmall, Tokens.padding.small, Tokens.rounding.full, Tokens.spacing.extraSmall, Tokens.spacing.small, Tr.tr, Tr.trCtx

### modules/notch/LockPill.qml 

 Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, Colours.palette.onPrimaryContainer, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.primary, Colours.palette.primaryContainer, Colours.palette.surfaceContainerHighest, ColumnLayout, Hypr.capsLock, Hypr.numLock, Hypr.qml, Layout.alignment, MaterialIcon, NotchIsland.lockKind, NotchIsland.lockState, Qt.AlignVCenter, QtQuick.Layouts, RowLayout, StyledRect, StyledText, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.label.small, Tokens.padding.small, Tokens.rounding.full, Tokens.spacing.medium, Tr.tr, Tr.trCtx

### modules/notch/NotifPill.qml 

 Caelestia.Config, Caelestia.Scheme, ClipRect, ColouredIcon, Colours.palette.error, Colours.palette.onError, Colours.palette.onSecondaryContainer, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.secondaryContainer, ColumnLayout, Config.notch.maxTitleWidth, Image, Image.PreserveAspectCrop, Layout.alignment, Layout.maximumWidth, Loader, MaterialIcon, Math.max, Math.round, NotchIsland.notifAppIcon, NotchIsland.notifAppIcon.endsWith, NotchIsland.notifAppIcon.includes, NotchIsland.notifAppName, NotchIsland.notifBody.replace, NotchIsland.notifImage, NotchIsland.notifSummary, NotchIsland.notifUrgency, NotchIsland.qml, Notification.qml, NotificationUrgency.Critical, QsWindow.window, Qt.AlignVCenter, Qt.resolvedUrl, Qt.size, QtQuick.Layouts, Quickshell.Services.Notifications, Quickshell.hasThemeIcon, Quickshell.iconPath, RowLayout, StyledRect, StyledText, Text.ElideRight, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.label.small, Tokens.padding.extraLarge, Tokens.rounding.full, Tokens.sizes.notifs.badge, Tokens.spacing.medium

### modules/notch/Pill.qml 

 Anim, Anim.DefaultEffects, Anim.DefaultSpatial, Audio.cava, Audio.cava.values, Caelestia.Components, Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, Caelestia.Services, Colours.palette.inversePrimary, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.outlineVariant, Colours.palette.primary, ColumnLayout, Component, Component.onCompleted, Config.notch.artistFirst, Config.notch.compact, Config.notch.maxTitleWidth, Config.notch.showArtist, Connections, ContentWindow.qml, CoverArt, Date.now, Font.DemiBold, IconButton, IconButton.Text, Item, Layout.alignment, Layout.maximumWidth, Layout.preferredHeight, Layout.preferredWidth, Loader, LockPill, Mark, Math.abs, Math.floor, Math.max, Math.min, Math.round, Math.sin, Music.artist, Music.coverPath, Music.playing, Music.title, NotchIsland.downloadsTucked, NotchIsland.recordingTucked, NotchIsland.stopwatchTucked, NotchIsland.timerTucked, NotifPill, PanelBg, PillCover, Players.getArtUrl, Players.recentPlayer, PowerSaving.animations, PowerSaving.fps, PowerSaving.frameMs, PowerSaving.pauseVisualisers, PrivacyPill, Qt.AlignHCenter, Qt.AlignVCenter, Qt.callLater, QtQuick.Layouts, RowLayout, ServiceRef, StyledRect, StyledText, Text.ElideRight, Time.amPmStr.toLowerCase, Time.format, Time.hourStr, Time.minuteStr, Timer, Tokens.anim.durations.expressiveDefaultEffects, Tokens.anim.durations.normal, Tokens.font.icon.medium, Tokens.font.icon.small, Tokens.font.label.builders.large.weight, Tokens.font.label.large, Tokens.font.label.small, Tokens.font.title.builders.small.weight, Tokens.font.title.small, Tokens.padding.extraLarge, Tokens.padding.extraSmall, Tokens.padding.large, Tokens.padding.medium, Tokens.padding.small, Tokens.rounding.small, Tokens.spacing.extraSmall, Tokens.spacing.medium, Tr.trCtx, Units.twelveHourClock, VisualiserBars

### modules/notch/PluginBubbles.qml 

 Bubble, Caelestia.Config, Loader, Loader.Error, Math.max, Object.keys, Object.values, Plugins.activities, Plugins.fail, Plugins.qml, Qt.binding, Qt.createComponent, Repeater, Row, ScriptModel, Tokens.spacing.small

### modules/notch/PrivacyPill.qml 

 Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, Colours.palette.onPrimaryContainer, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.primary, Colours.palette.primaryContainer, Colours.palette.surfaceContainerHighest, ColumnLayout, Layout.alignment, LockPill.qml, MaterialIcon, NotchIsland.privacyApp, NotchIsland.privacyKind, NotchIsland.privacyOn, Privacy.qml, Qt.AlignVCenter, QtQuick.Layouts, RowLayout, StyledRect, StyledText, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.label.small, Tokens.padding.small, Tokens.rounding.full, Tokens.spacing.medium, Tr.tr, Tr.trCtx

### modules/notch/RecordingSegment.qml 

 Animation.Infinite, Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, Caelestia.Services, Colours.palette.error, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.outline, ColumnLayout, Easing.InOutSine, IconButton, IconButton.Text, Item, Layout.alignment, Layout.rightMargin, LayoutMirroring.childrenInherit, LayoutMirroring.enabled, MaterialIcon, Math.max, Math.min, Math.round, NumberAnimation, Pill.qml, PowerSaving.animations, Qt.AlignVCenter, QtQuick.Layouts, Recorder.stopRecording, Recorder.togglePause, Recording.elapsedDisplay, Recording.paused, Recording.qml, Recording.running, RowLayout, StateLayer, StyledRect, StyledText, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.mono.small, Tokens.padding.extraSmall, Tokens.rounding.full, Tokens.spacing.extraSmall, Tokens.spacing.small, Tr.tr

### modules/notch/ShelfSegment.qml 

 CAnim, Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, Colours.palette.onPrimary, Colours.palette.onPrimaryContainer, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.primary, Colours.palette.primaryContainer, DropArea, IconButton, IconButton.Text, Item, Layout.alignment, Layout.rightMargin, LayoutMirroring.childrenInherit, LayoutMirroring.enabled, MaterialIcon, Math.max, Math.min, Qt.AlignVCenter, Qt.CopyAction, QtQuick.Layouts, Repeater, RowLayout, Shelf.clear, Shelf.count, Shelf.draggingOut, Shelf.items.slice, Shelf.qml, ShelfTile, StyledRect, StyledText, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.label.medium, Tokens.font.label.small, Tokens.padding.extraSmall, Tokens.padding.small, Tokens.rounding.full, Tokens.spacing.extraSmall, Tokens.spacing.small, Tr.tr

### modules/notch/StopwatchSegment.qml 

 Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, CircularProgress, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.outline, Colours.palette.outlineVariant, Colours.palette.tertiary, ColumnLayout, IconButton, IconButton.Text, Item, Layout.alignment, Layout.rightMargin, LayoutMirroring.childrenInherit, LayoutMirroring.enabled, Math.max, Math.min, Math.round, Pill.qml, Qt.AlignVCenter, Qt.alpha, QtQuick.Layouts, RowLayout, StateLayer, Stopwatch.currentSplit, Stopwatch.display, Stopwatch.format, Stopwatch.laps.length, Stopwatch.minuteProgress, Stopwatch.qml, Stopwatch.running, Stopwatch.shortDisplay, StyledText, Text.AlignHCenter, Text.Fit, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.label.medium, Tokens.font.mono.small, Tokens.padding.extraSmall, Tokens.rounding.full, Tokens.spacing.extraSmall, Tokens.spacing.small, Tr.tr

### modules/notch/TimerSegment.qml 

 Bubble.qml, Caelestia.Config, Caelestia.I18n, Caelestia.Scheme, CircularProgress, Colours.palette.onSurface, Colours.palette.onSurfaceVariant, Colours.palette.outline, Colours.palette.outlineVariant, Colours.palette.primary, Colours.palette.tertiary, ColumnLayout, CountdownTimer.dismiss, CountdownTimer.display, CountdownTimer.endAt, CountdownTimer.finished, CountdownTimer.progress, CountdownTimer.qml, CountdownTimer.running, IconButton, IconButton.Text, Item, Layout.alignment, Layout.rightMargin, LayoutMirroring.childrenInherit, LayoutMirroring.enabled, MaterialIcon, Math.max, Math.min, Math.round, Pill.qml, Qt.AlignVCenter, Qt.alpha, Qt.formatTime, QtQuick.Layouts, RowLayout, StateLayer, StyledText, Text.AlignHCenter, Text.Fit, TimerRing.qml, Tokens.font.icon.small, Tokens.font.label.large, Tokens.font.label.medium, Tokens.font.label.small, Tokens.padding.extraSmall, Tokens.rounding.full, Tokens.spacing.extraSmall, Tokens.spacing.small, Tr.tr, Units.twelveHourClock

### modules/notch/Wrapper.qml 

 Anim, Anim.DefaultEffects, Anim.DefaultSpatial, Anim.FastSpatial, Array.isArray, Audio.cava, Audio.cava.values, Bubble, Bubble.qml, Caelestia.Config, Caelestia.Services, Config.bar.entries.values.some, Config.notch.align, Config.notch.compact, Config.notch.enabled, Config.notch.showClock, Config.notch.showDownloads, Config.notch.showDuration, Config.notch.showMusic, Config.notch.showOnEmptyWorkspace, Config.notch.showRecording, Config.notch.showTimer, Config.notch.showWithWindows, Connections, ContentWindow.qml, CountdownTimer.active, CountdownTimer.qml, DockPrefs.enabled, DownloadSegment, Downloads.busy, GlobalConfig.general.battery.powerManagement.notchVisualiserOnBattery, HoverHandler, Hypr.monitorFor, Hyprland.refreshToplevels, Interactions.qml, Item, JSON.parse, Loader, Math.abs, Music.lastPlayedAt, Music.playing, Music.recentlyPlaying, NotchIsland.activity, NotchIsland.authActive, NotchIsland.downloadsTucked, NotchIsland.hasActivity, NotchIsland.qml, NotchIsland.recordingTucked, NotchIsland.stopwatchTucked, NotchIsland.timerTucked, PanelAlign.End, PanelAlign.Start, Panels.qml, Pill, Pill.qml, Players.active, Players.browserDropped, Players.recentPlayer, Players.rememberedAt, PluginBubbles, PluginBubbles.qml, PowerSaving.animations, PowerSaving.onBattery, PowerSaving.pauseVisualisers, Qt.callLater, Quickshell.Hyprland, Quickshell.Io, Quickshell.env, Recording.running, RecordingSegment, Regions.qml, ServiceRef, Shelf.add, Shelf.count, Shelf.hoverRefs, Shelf.peek, Shelf.qml, ShelfSegment, ShellState.componentsFor, Socket, SplitParser, Stopwatch.active, StopwatchSegment, Timer, TimerSegment, Wrapper.qml

### services/Audio.qml 

 AudioMirror.isMirrorNode, BeatTracker, Caelestia.Config, Caelestia.I18n, Caelestia.Services, CavaProvider, Component.onCompleted, Connections, CustomShortcut, FileView, GlobalConfig.services.audioIncrement, GlobalConfig.services.maxVolume, GlobalConfig.services.visualiserBars, GlobalConfig.utilities.toasts.audioInputChanged, GlobalConfig.utilities.toasts.audioOutputChanged, InternalIpc.Handler, JSON.parse, JSON.stringify, Math.max, Math.min, Object.values, Paths.state, Pipewire.defaultAudioSink, Pipewire.defaultAudioSource, Pipewire.nodes, Pipewire.nodes.values, Pipewire.preferredDefaultAudioSink, Pipewire.preferredDefaultAudioSource, Plugins.audioRoutes, Plugins.settled, PwObjectTracker, Quickshell.Io, Quickshell.Services.Pipewire, Singleton, SoundEffects.play, Timer, Toaster.toast, Tr.tr, Tr.trCtx

### services/CountdownTimer.qml 

 Caelestia.I18n, Date.now, Icons.qml, Math.floor, Math.max, Math.round, Quickshell.execDetached, Singleton, SoundEffects.playAlert, Timer, Tr.tr

### services/Hypr.qml 

 Array.from, Caelestia.Config, Caelestia.I18n, Caelestia.Services, Component.onCompleted, Connections, CustomShortcut, EmojiPicker.qml, FileView, GlobalConfig.bar.workspaces.ignoredTags, GlobalConfig.notifPopout.gestureFingers, GlobalConfig.notifPopout.gestures, GlobalConfig.overview.gestureFingers, GlobalConfig.overview.gestures, HyprExtras, Hyprland.activeToplevel, Hyprland.dispatch, Hyprland.focusedMonitor, Hyprland.focusedWorkspace, Hyprland.monitorFor, Hyprland.monitors, Hyprland.monitors.values.some, Hyprland.refreshMonitors, Hyprland.refreshToplevels, Hyprland.refreshWorkspaces, Hyprland.toplevels, Hyprland.workspaces, HyprlandMonitor, HyprlandToplevel.address, HyprlandWorkspace, InternalIpc.Handler, JSON.parse, Keybinds.customBinds.map, Keybinds.qml, Math.abs, Math.max, Math.min, Object.assign, Object.keys, Object.values, Plugins.actions, Process, Quickshell.Hyprland, Quickshell.Io, Quickshell.env, Quickshell.screens.some, Singleton, StdioCollector, Timer, Tr.trCtx, WindowCard.qml

### services/NotchIsland.qml 

 Caelestia.Config, Caelestia.Models, Caelestia.Services, Connections, CountdownTimer.active, Downloads.busy, GlobalConfig.notch.enabled, GlobalConfig.notch.keyLockDuration, GlobalConfig.notch.notifApps, GlobalConfig.notch.notifDuration, GlobalConfig.notch.notifsTakeOver, GlobalConfig.notch.privacyDuration, GlobalConfig.notch.showKeyLocks, GlobalConfig.notch.showNotifs, GlobalConfig.notch.showPrivacy, Hypr.capsLock, Hypr.keyboard, Hypr.numLock, Notifs.notified, Notifs.store.takePopup, Pill.qml, Recording.running, ShellState.notchCovered, Singleton, Stopwatch.active, Timer

### services/Players.qml 

 Caelestia.Config, Connections, CustomShortcut, Date.now, GlobalConfig.services.defaultPlayer, GlobalConfig.services.playerAliases.values.find, Instantiator, InternalIpc.Handler, Mpris.players, Mpris.players.values, Music.lastPlayedAt, Music.playing, Music.recentlyPlaying, Music.togglePlaying, PersistentProperties, Quickshell.Io, Quickshell.Services.Mpris, Singleton, Timer

### services/Plugins.qml 

 CONTRIBUTING.md, Caelestia.Config, Caelestia.I18n, Component.Ready, Component.onCompleted, Component.onDestruction, FileView, GlobalConfig.background.deskMenu, GlobalConfig.bar.entries, GlobalConfig.utilities.cards.order, GlobalConfig.utilities.quickToggles, Holder, JSON.parse, JSON.stringify, JsonAdapter, LoggingCategory, LoggingCategory.Info, Object.assign, Object.keys, Object.values, Paths.state, PluginSlot.qml, Process, Qt.createComponent, Quickshell.Io, Quickshell.shellPath, Scope, Singleton, SplitParser, StdioCollector, Toast.Error, Toast.Info, Toast.Success, Toaster.toast, Tr.tr, Tr.trMarked, Variants

### services/PowerSaving.qml 

 Binding, Caelestia.Config, Caelestia.Services, Caelestia.State, Component.onCompleted, Connections, GameMode.enabled, GlobalConfig.general.battery.powerManagement, HyprSunset.active, HyprSunset.available, HyprSunset.loaded, HyprSunset.setTransientEnabled, IdleInhibitor.mode, IdleInhibitor.off, IdleInhibitor.preventLockAndSleepMode, Math.round, PersistentState.appliedDnd, PersistentState.doNotDisturb, PersistentState.savedDnd, PowerProfile.Performance, PowerProfile.PowerSaver, PowerProfiles.profile, Quickshell.Services.UPower, RuntimeState.appliedIdleMode, RuntimeState.appliedNightLight, RuntimeState.savedIdleMode, RuntimeState.savedNightLight, Singleton, UPower.onBattery

### services/Privacy.qml 

 Audio.getStreamName, Pipewire.linkGroups.values, Pipewire.nodes.values.filter, Process, PwObjectTracker, Quickshell.Io, Quickshell.Services.Pipewire, Singleton, SplitParser, StdioCollector, Timer

### services/Recording.qml 

 Caelestia.Config, Caelestia.Services, GlobalConfig.bar.entries.values.some, GlobalConfig.notch.showRecording, Math.floor, NotchDemo.qml, Recorder.elapsed, Recorder.paused, Recorder.running, ServiceRef, Singleton, SoundEffects.play, Timer

### services/Shelf.qml 

 Array.from, FileView, Images.isValidImageByName, IpcHandler, JSON.parse, JSON.stringify, Paths.state, Paths.toLocalFile, Process, Quickshell.Io, Singleton, StdioCollector, Timer

### services/Stopwatch.qml 

 Date.now, Math.floor, Math.max, PowerSaving.frameMs, Singleton, Timer

### components/widgets/ShelfTile.qml 

 Caelestia.Config, Caelestia.Scheme, Colours.palette.errorContainer, Colours.palette.onErrorContainer, Colours.palette.onSurface, Colours.palette.primary, Colours.tPalette.surfaceContainerHighest, Drag.Automatic, Drag.active, Drag.dragType, Drag.imageSource, Drag.mimeData, Drag.onDragFinished, Drag.onDragStarted, Drag.proposedAction, Drag.supportedActions, DragHandler, HoverHandler, Image, Image.Error, Image.PreserveAspectCrop, Item, MaterialIcon, Math.max, Qt.ClosedHandCursor, Qt.CopyAction, Qt.OpenHandCursor, Shelf.draggingOut, Shelf.glyphFor, Shelf.qml, Shelf.remove, Shelf.uriFor, Shelf.uriList, StyledRect, StyledText, TapHandler, Text.AlignHCenter, Text.ElideMiddle, Tokens.font.icon.builders.large.scale, Tokens.font.icon.builders.small.scale, Tokens.font.label.small, Tokens.rounding.full, Tokens.rounding.small, Tokens.spacing.extraSmall

### components/Anim.qml 

 Anim.DefaultEffects, Anim.DefaultSpatial, Anim.EmphasizedExtraLarge, Anim.EmphasizedSmall, Anim.FastEffects, Anim.FastSpatial, Anim.SlowEffects, Anim.SlowSpatial, Anim.StandardSmall, Caelestia.Config, NumberAnimation, PowerSaving.animations, Tokens.anim.durations, Tokens.anim.durations.expressiveDefaultEffects, Tokens.anim.durations.expressiveDefaultSpatial, Tokens.anim.durations.expressiveFastEffects, Tokens.anim.durations.expressiveFastSpatial, Tokens.anim.durations.expressiveSlowEffects, Tokens.anim.durations.expressiveSlowSpatial, Tokens.anim.durations.normal, Tokens.anim.emphasized, Tokens.anim.expressiveDefaultEffects, Tokens.anim.expressiveDefaultSpatial, Tokens.anim.expressiveFastEffects, Tokens.anim.expressiveFastSpatial, Tokens.anim.expressiveSlowEffects, Tokens.anim.expressiveSlowSpatial, Tokens.anim.standard, Type

### components/CAnim.qml 

 Caelestia.Config, ColorAnimation, PowerSaving.animations, Tokens.anim.durations.expressiveSlowEffects, Tokens.anim.expressiveSlowEffects

### modules/polkit/Polkit.qml 

 Anim.DefaultSpatial, Binding, Connections, Content, Content.qml, ExclusionMode.Ignore, Hypr.focusedMonitor, Hypr.monitorFor, Loader, LoggingCategory, LoggingCategory.Warning, PolkitAgent, Quickshell.Services.Polkit, Quickshell.Wayland, Scope, Screens.screens, Screens.screens.find, StyledWindow, Timer, WlrKeyboardFocus.Exclusive, WlrKeyboardFocus.None, WlrLayer.Overlay, WlrLayershell.exclusionMode, WlrLayershell.keyboardFocus, WlrLayershell.layer

## Native and host closure

The complete shallow clones confirmed the file versions used for extraction. The map below adds the rendering and plugin sources located during the full-tree follow-up. The inventory is static and cannot resolve arbitrary plugin code or runtime-selected types.

* modules/nexus/pages/panels/NotchPanel.qml and LayoutPage.qml edit Config/notchconfig.hpp and PanelAlign. Battery management uses generalconfig.hpp. Config/tokens.hpp supplies curves, padding, spacing, radii, duration and bar metrics. appearanceconfig.hpp supplies label, title, mono and icon styles. The local configuration flattens the battery setting.
* ContentWindow.PanelBg → BlobRect → BlobShape, BlobGroup, BlobMaterial and BlobInvertedRect → Qt Quick scene graph and shaders/blob.vert and blob.frag compiled by qsb. A second rectangle above the edge substitutes for the full desktop frame. The notch uses one stretched shape over side activities. MultiEffect supplies the shadow. Sibling drawers, wallpaper and frame are excluded.
* CircularProgress → QtQuick.Shapes and native WavyLine. VisualiserBars → QQuickPaintedItem and per-bar spring integration. The new NotchCore module links Qt Quick and Qml and builds these together with the original Downloads singleton. Stock shell plugin modules are not needed.
* CoverArt originally uses M3Shapes, FadeImage, Mask and LoadingIndicator. The local version uses Qt Quick Effects and asynchronous image loading. StateLayer, IconButton, MaterialIcon and ClipRect are smaller adapters. Text uses plain text and the bundled OFL font.
* The separate novae-dots/plugins builds service uses gh for run list, jobs and GraphQL checks. The local registry exposes only this packaged plugin and uses a local JSON file. It does not load arbitrary plugin paths supplied through IPC.
* Polkit depends on Quickshell.Services.Polkit, a session agent and the shared drawer geometry. No session code is included. The host's NotifStore in current Caelestia differs from the QML list on the installed shell. See INTEGRATION.md for both boundaries.
