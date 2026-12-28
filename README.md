# Caelestia-Notch

An independent Quickshell port of the [Novae notch](https://github.com/novae-dots/shell/tree/eba36d185fc1be63c21cf7ba7595e370237d11c3/modules/notch) for Hyprland. It runs as its own layer surface beside Caelestia or on its own. This is a development release with [known parity gaps](FEATURE_PARITY.md). It does not replace the shell, bar, notification daemon or Polkit agent.

**[Install alongside Caelestia](docs/CAELESTIA.md)** · [Mouse controls](#mouse-controls) · [Configuration](#configuration-and-integrations) · [Troubleshooting](docs/TESTING.md#common-problems)

**[▶ Watch the Caelestia Notch demo](https://github.com/armanjamwal0/Caelestia-Notch/raw/refs/heads/main/docs/videos/recording_20261228_08-59-53.mp4)** · 4 min 4 sec · MP4 (24.2 MB)

[![Watch the demo – music controls with album art and a circular visualizer](docs/images/music.png)](https://github.com/armanjamwal0/Caelestia-Notch/raw/refs/heads/main/docs/videos/recording_20261228_08-59-53.mp4)

<details>
<summary>Optional countdown, file shelf and connected devices</summary>

![Timer panel](docs/images/timer.png)
![File shelf](docs/images/files.png)
![Devices panel](docs/images/devices.png)

</details>

Screenshots show the QML panels rendered with sample data. [Maintenance and recovery guide](docs/MAINTENANCE.md)

## Features

| Activity | How to use it |
|---|---|
| Clock and dashboard | On an empty workspace, hover over the upper edge to open Caelestia’s dashboard. |
| Timer and stopwatch | Choose Stopwatch to record laps. Enable `showTimer` for the optional countdown. |
| Music | Play media in an MPRIS player such as Spotify. Hover for track details and click the cover for controls. Install CAVA for live dots or bars. Click the visualizer to switch styles. |
| File shelf | Drop files onto the island. Right-click the clock to open or hide the shelf. Right-click a tile to forget its path. |
| Downloads | See browser, Steam, terminal and package transfers. The bar shows a percentage when the source supplies a total. |
| Recording | See elapsed time for a supported gpu-screen-recorder session. |
| Power and Bluetooth | Plug or unplug the charger to see the battery ring and percentage. Connecting a Bluetooth device briefly shows its name beside the clock or music. |
| Device indicators | See microphone and camera activity and Caps Lock or Num Lock changes when the system exposes those events. |
| Notifications | An optional [Caelestia bridge](docs/INTEGRATION.md) forwards popups from selected applications. |
| GitHub Actions | Opt in to watch builds for selected repositories with the GitHub CLI. |

The [feature checklist](FEATURE_PARITY.md) distinguishes tested interactions from partial support. Standalone mode includes local controls and activities. Caelestia owns its dashboard, notifications and authentication prompts.

## Build and install

Use a native Wayland Hyprland session and a recent Quickshell with Wayland, Hyprland, MPRIS, UPower, Bluetooth, PipeWire, IPC and notification types. Use Qt matching the installed Quickshell. The tested machine runs Fedora 45, Qt 6.11.2, Quickshell 0.2.1 revision dacfa9d and Hyprland 0.57.2. Other distributions have not been tested.

* Fedora package starting point — git, gcc-c++, cmake, qt6-qtbase-devel, qt6-qtdeclarative-devel, qt6-qtshadertools-devel, quickshell, python3, file and fontconfig.
* Arch, CachyOS and EndeavourOS — git, base-devel, cmake, qt6-base, qt6-declarative, qt6-shadertools, quickshell, python and file.
* Other distributions need equivalent development files, a C++20 toolchain, Qt Quick Effects, Shapes and Layouts, qsb and the above Quickshell modules. Minimum requested by CMake is Qt 6.6. Package availability and Qt compatibility vary.
* Install **Material Symbols Rounded** for icon ligatures. Google Sans Flex ships with the project. CaskaydiaCove NF is optional for monospace labels.
* Optional programs include cava for live audio, inotifywait from inotify-tools for cameras, notify-send for timer alerts, pw-play with sound-theme-freedesktop for the alarm, gpu-screen-recorder for recording and gh for builds. The installer never invokes a package manager.

```sh
git clone https://github.com/armanjamwal0/Caelestia-Notch.git
cd Caelestia-Notch
./install.sh
caelestia-notch doctor
caelestia-notch start
```

The launcher is in `~/.local/bin` and the app lives under `$XDG_DATA_HOME/caelestia-notch` (normally `~/.local/share/caelestia-notch`).

For all users, run `sudo ./install.sh --system` from a trusted checkout. This builds in the checkout and installs under /usr/local. Combine with --autostart for /etc/xdg/autostart. Run the application as the logged-in user. Choose one installation scope.

## Start automatically after logout or reboot

Per-user installs enable startup by default. The notch closes at logout and returns automatically the next time you sign in to Hyprland.

If you have the systemd user service installed, run this once to start it now and enable it for future logins.

```sh
systemctl --user enable --now caelestia-notch.service
```

Check with `systemctl --user is-enabled caelestia-notch.service`. It should print `enabled`.

If the unit is missing, see [automatic startup](docs/CAELESTIA.md#4-automatic-startup). Sessions without an active Hyprland systemd target use XDG autostart where supported. For manual startup use `./install.sh --no-autostart`.

## Expanded island

Hover over the lower part of the central pill for a moment to preview **Home**. Move away to close it. Click the pin or choose a tab to keep the panel open until you click outside or press Escape. Unpin to restore automatic closing. Set `"hoverHome": false` in the notch config to keep click-only access. The top edge remains available for Caelestia.

![Home preview with sample media and quick controls](docs/images/home.png)

The [Island live demo](https://islandapp.pro/en#live) and [Notch for Windows](https://apple-notch.vercel.app/) inspired the Home layout. Click the clock or cover art for direct access to Home or Music. Playback and timers continue when you close the panel. All tabs share one softly blurred background from the selected player’s album cover. Missing artwork leaves the normal Caelestia colours visible. No desktop blur rule is required.

* **Home** shows playback controls or the clock alongside a seven-day date strip, plus shortcuts for Stopwatch, Downloads, Files and Devices.
* **Downloads** lists active transfers with filenames, rates and progress. Click the download bar on the pill to open it directly. The small dismiss button hides the indicator while the transfer continues.
* **Music** shows the cover, title, artist, source selector, elapsed and remaining time and player-supported controls. For optional synchronized lyrics, supply a local timestamped LRC file under `~/.config/caelestia-notch/lyrics/Artist - Title.lrc`. Use the exact artist and title reported by the player. Replace slashes and backslashes with underscores. Use `Title.lrc` when the artist is missing. Reopen Music after adding a file. A lyrics icon appears for a matching file with valid timestamps when the player reports position. No lyrics service is contacted.
* **Stopwatch** keeps running when you switch panels. Set `"showTimer": true` to restore the combined Timer and Stopwatch panel.
* **Files** shows the saved shelf with image thumbnails, file names and drag targets. Click a tile icon to copy its file URI with optional `wl-copy` from wl-clipboard. Paste support depends on the target app. Right-click removes the reference. The notch does not read clipboard history or send files to a phone.
* **Devices** shows the laptop and connected Bluetooth accessories. Battery meters appear only when UPower or BlueZ supplies a level. KDE Connect media players appear in Music independently of Bluetooth pairing.

## Mouse controls

Click the clock to open Home. With the optional countdown enabled, the clock opens the combined timing controls instead. Drag around the timer ring or click its centre and type a duration. A single number means minutes. Use `1:30` for 90 seconds. Click **Start**. The stopwatch has a lap flag while running and a reset button when paused.

Click **album artwork** to open playback controls for the displayed player. Use previous, play or pause, next, shuffle and repeat. Click the progress bar to seek. Controls follow the capabilities the player advertises. Click the artwork again to close. The music, timer and stopwatch panels expand from the same island.

With two or more available players, use the arrows beside the source name to choose which one the notch displays and controls. **Auto** follows active playback again. Manual selection lasts until you choose Auto, the player disappears or the notch restarts. Selecting a source does not start, pause or transfer playback. Spotify, Brave and phones exposed by KDE Connect need to appear as MPRIS players. Audio playing only on a phone will not drive the computer’s local CAVA visualizer.

Click either activity ring to reopen its controls. Click the clock again or press Escape to dismiss the panel while timing continues. Right-click the clock to open the file shelf. Right-click it again to hide the shelf and keep its contents. Right-click an individual tile to remove just its reference. The original file stays in place. You can also drop files directly onto the visible notch.

When the island is hidden, search for **Notch File Shelf** in your application launcher while the notch is running. This temporarily reveals the shelf even over fullscreen. Point at the shelf to keep it open. It retracts five seconds after you leave on a fullscreen workspace. A drag alone cannot reveal a hidden surface. If the launcher is inaccessible in fullscreen, see the [optional shortcut](docs/CAELESTIA.md#fullscreen-shelf).

In Caelestia mode, hover over the top quarter of the island briefly to open the dashboard. The rest of the clock stays available for clicks. Media, downloads and device indicators respond to their services automatically.

## Downloads and system updates

Browser download indicators hide when you open a tiled or floating window on the same workspace. Return to an empty workspace to see progress again. Terminal and update indicators still respect `showWithWindows`. Click the file to see all active transfers. Fullscreen and dashboard visibility rules still apply. Music keeps its waveform during simultaneous downloads.

- Brave, Chromium and Chrome can supply extra information when you enable `"browserDownloadSizes": true`. This is off by default. For a matching active `.crdownload`, the helper requests the target filename and total bytes from the local profile’s downloads table in read-only mode. It skips visited pages and URLs. Private sessions, uncommitted records and servers that omit sizes can leave the total unavailable.
- The Linux observer detects regular writable files held by your own `curl`, `wget` and `wget2` processes using the executable on PATH. No shell alias or root access is needed. It reads file metadata without reading command arguments or file contents. Pipes, very short transfers and other tools can be missed. Auxiliary output files may appear. The growing file supplies bytes and speed, usually without a total.
- On Fedora the observer follows new package events in readable `/var/log/dnf5.log` entries. Download and install percentages use completed packages within each phase. DNF5 logging settings and format can affect detection. The Qt D-Bus watcher receives PackageKit transaction progress over the system bus. Offline reboot updates are outside the desktop session.
- Set `"showDownloads": false` to stop the observers. None of these features run package commands or modify downloads.

### Cancel a browser download

For a per-user installation, register the optional local bridge once.

```sh
"${XDG_DATA_HOME:-$HOME/.local/share}/caelestia-notch/integrations/browser/bridge.py" install
```

Open `brave://extensions` or `chrome://extensions`, turn on **Developer mode**, choose **Load unpacked**, and select the extension folder printed by the command. Chromium asks for downloads and native messaging access. Use a native Linux browser installation. This bridge has been tested in an isolated Brave profile.

Return to an empty workspace, click the progress bar and choose **Cancel**, then **Confirm** beside the file within four seconds. The small dismiss icon still only hides the bar. The extension asks the browser to cancel an active download after rechecking its ID, start time and destination. The browser handles partial file cleanup. Without the extension or for private sessions, use the browser’s downloads page.

The extension communicates locally over a private runtime socket while normal downloads are active. It reports filename, target path, start time, browser ID and byte counts. It does not transmit URLs. It works independently of `browserDownloadSizes`. To disconnect, remove the extension in the browser and run the bridge command with `remove` instead of `install`.

## Music visualizer

During playback the island stays wide so the current artist and title remain visible. A wave follows the live CAVA levels along the lower edge of the pill or open panel. It stops on pause or when power saving disables analysis.

Install `cava` and restart the notch once if it was already running. Play a track in an MPRIS player on a visible workspace. Click the animation next to the clock to switch between **dots** and **bars** for the current session. Both styles use the same live audio levels. The expanded Music panel uses that same CAVA feed for a ring of bars around the artwork. Its header shows the laptop battery icon, percentage and a bolt while charging. Clicking the artwork opens playback controls.

To keep your preferred style after restart, set `visualiserStyle` to `"dots"` (default) or `"bars"` in `~/.config/caelestia-notch/config.json`. For continuous playback animation on battery, merge these keys into the existing JSON object.

```json
{
  "visualiserStyle": "dots",
  "notchVisualiserOnBattery": true
}
```

The upstream battery setting defaults to false, so only brief track changes animate on battery unless you opt in. Power Saver still pauses the visualizer. Use `caelestia-notch status` to check playback, CAVA availability, incoming levels and battery settings.

## Commands

```sh
caelestia-notch
caelestia-notch start
caelestia-notch stop
caelestia-notch restart
caelestia-notch toggle
caelestia-notch reload
caelestia-notch status
caelestia-notch doctor
```

Status returns JSON when running and exits 3 when stopped. Control uses the absolute shell.qml path on the current display. A shell reload can reset in-memory activities. Configuration changes apply live without requesting a shell reload.

```sh
caelestia-notch ipc notch timer 300
caelestia-notch ipc notch toggleTimer
caelestia-notch ipc notch resetTimer
caelestia-notch ipc notch stopwatch
caelestia-notch ipc notch lap
caelestia-notch ipc notch resetStopwatch
caelestia-notch ipc shelf peek
caelestia-notch ipc shelf list
caelestia-notch ipc shelf add "$HOME/Documents"
caelestia-notch ipc shelf clear
```

Hover a bubble to expand it. A close glyph tucks eligible bubbles away. Click their small glyph in the pill to restore them. Click a timer or stopwatch circle to open its controls. Drop local files on the visible notch or call shelf peek when it is hidden. Drag tiles out to applications that accept URI lists. Clear removes references only. The shelf and build watch list live in XDG_STATE_HOME/caelestia-notch (normally ~/.local/state/caelestia-notch). They contain local paths and repository names in plain text.

## Configuration and integrations

Edit **~/.config/caelestia-notch/config.json** or the equivalent XDG_CONFIG_HOME path. See [all defaults](config/config.json). The file is flat. Durations are milliseconds. Omitted keys inherit defaults. Use start, center or end for align. Set mode to auto, caelestia or standalone. Auto checks the running shell on launch. Restart after changing hosts.

* On an empty workspace the clock appears with active media and activities. A tiled workspace with a vertical bar or active-window label hides standing content by upstream design. Try an empty workspace before diagnosing a missing notch. Floating windows can cover the standing pill. Fullscreen hides it.
* `showBattery` and `showBluetooth` control temporary device indicators. Both default to true. `deviceDuration` defaults to 3200 ms. UPower supplies the laptop percentage and BlueZ supplies Bluetooth connections. Existing connections at startup are ignored.
* showMusic controls standing media. The brief track-change pill is separate. Spotify and browser tabs must advertise MPRIS. Browser media integration and artwork availability vary. Both visualizer styles respond from the first CAVA samples. Battery animation uses notchVisualiserOnBattery, normally false. A power-saver profile suspends animation.
* The countdown is hidden by default. Older installations may still have `"showTimer": true` in their user config. Downloads need no browser extension. The upstream watcher checks the XDG Downloads directory for .crdownload, .part, .download and .opdownload. The filename, received size and transfer speed appear without hovering. A horizontal bar fills as the download advances and shows the percentage and remaining bytes alongside it. If the browser provides no total, the line pulses and the received size updates. Partial files with no writes for 60 seconds drop out of the activity list. A file watch brings them back when writing resumes, including after browser restarts. This timeout also hides long network stalls. The watcher never changes or deletes the files. Steam must be running and writing app manifests in its standard or Flatpak libraries. Completion removes the activity.
* Recording detection follows one same-user gpu-screen-recorder process writing to an absolute file path. Replay buffers, multiple sessions and other backends are excluded. Pause tracking is local and may drift after external controls. Stop and pause validate identity and use a Linux pidfd.
* Notification routing and per-screen drawer visibility require the [optional Caelestia bridge](docs/INTEGRATION.md). The default notifApps array is empty. Use e.g. `"notifApps": ["discord", "signal"]` after connecting the bridge. showPolkit is retained for config compatibility only. Existing system authentication remains in charge.
* GitHub monitoring is off by default. Enable buildWatcher, authenticate gh with your own account, then run `caelestia-notch ipc builds addRepo OWNER/REPO`. Use removeRepo, getRepos, refresh or dismiss on the same target. The original service checks watched repositories about once a minute when idle and every ten seconds during a build. Running time is an estimate, not a GitHub percentage.

## Updates and removal

The installer keeps the previous managed build for `./rollback.sh`. See [maintenance and recovery](docs/MAINTENANCE.md) before updating. Stop the running instance before replacing native libraries. Run `./update.sh` from a checkout with a configured upstream for a fast-forward pull and reinstall, then start again. Use `./install.sh` directly to rebuild local edits. Run `./uninstall.sh` from the checkout to remove the managed app and its autostart entry. Use the same --system flag for a system install and stop each user instance first. Settings and state are preserved.

See [troubleshooting and tests](docs/TESTING.md), [dependency map](docs/DEPENDENCIES.md), [attribution](ATTRIBUTION.md), [GPLv3](LICENSE) and the [upstream demo](https://cykler.dev/caelestia/demos/notch).
