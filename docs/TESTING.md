# Testing and troubleshooting

Build locally with `cmake -S . -B build -DCMAKE_BUILD_TYPE=Release` and `cmake --build build --parallel 2`. Run the following from the checkout.

| Test | Scope |
|---|---|
| `./tests/install.sh` | Installs into a temporary home, checks the launcher and XDG autostart, reinstalls, checks that user settings survive and removes the temporary installation. |
| `./tests/offscreen.sh` | Uses an isolated XDG tree, test fixtures, Qt offscreen and a regular test window. Checks the live activity manager, browser part-file discovery, clock geometry, concurrent timer and stopwatch, tuck, priority, filtering, expiry and file references. It does not validate GPU rendering or actual hardware events. |
| `./tests/offscreen.sh Controls` | Uses QtTest mouse events to open the timer, set the dial, start both clocks, close without stopping and reveal the shelf. |
| `./tests/offscreen.sh DownloadsTest` | Uses real temporary files to test inactivity, resuming, progress near completion, concurrent downloads and renames. |
| `./tests/offscreen.sh VisualiserTest` | Checks quiet and loud inputs, clicks between dots and bars, compares rendered PNGs and checks pause behavior. |
| `./tests/offscreen.sh PanelTest` | Clicks through all four tabs, checks shelf layout, simulated accessory levels and a local LRC timing fixture. |
| `./tests/offscreen.sh DevicesTest` | Checks power changes, Bluetooth event queuing, expiry and explicit fullscreen shelf visibility with isolated inputs. |
| `python3 -B tests/brave.py` | Optional. Runs headless Brave in a temporary profile, serves a localhost download, rejects a mismatched request and cancels the matching transfer. |
| `python3 tests/players.py` | Starts a private session bus with three test MPRIS services. Requires dbus-run-session, Python D-Bus and PyGObject. |
| `./tests/offscreen.sh MediaTest` | Exercises the Novae media controls with QtTest and a local player double, without controlling the desktop player. |
| `./tests/runtime.sh` | Runs a short-lived copy in the current Wayland session. Exercises the real layer window and timer IPC. The printed temporary directory can contain a capture of just the QML surface. |
| `./tests/cli.sh` | Starts a separate temporary launcher in the current session, samples resource use and checks commands and persistence. |

Only run the two session tests when a temporary second notch is acceptable. They do not edit the active desktop. Logs and captures from these tests can contain media titles or local file names. Do not publish them without checking their contents.

Run `./tests/check.sh` for shell syntax, default JSON, simulated Caelestia IPC changes, isolated installation and eleven offscreen QML suites. The installer tests use a mock systemd manager and verify migration from XDG startup, rollback and uninstall. A real logout and login is a separate desktop test.

The Home test moves the pointer from the pill to the preview, pins it, opens the Downloads shortcut and unpins to check automatic closing. On Wayland, also verify that typing continues in the original window during passive hover, outside clicks close pinned panels, and the top edge still opens the host dashboard.

The transfer tests create an isolated browser database and check exact matching, byte totals, fallback and package progress. `python3 -B tests/transfers.py` exercises DNF5 log patterns and package counts. Run `python3 tests/packages.py` with dbus-python and dbus-run-session to test the Qt PackageKit watcher on a private bus. WorkspaceTest checks tiled, floating and hidden windows and verifies that a first click only arms browser cancellation. For a live terminal check, download a file that takes several seconds with curl or wget and verify that the activity disappears when the process closes. Check real package progress during a scheduled update.

## Reproduction checklist

* Test on a clear workspace and a tiled one. Move a floating window over the notch, move it away, toggle fullscreen and switch outputs. Confirm clicks outside the visible surface reach the window underneath. Repeat at fractional scale and with a narrow monitor.
* Play a track in a real MPRIS player. Check cover, track changes, long names, pause, battery and player changes. Run a countdown and stopwatch concurrently. Expand, tuck and restore both. Confirm a notification supersedes media and the previous display returns.
* Download to the XDG directory and observe part creation, speed, completion and cancellation. Test a running Steam update. Confirm idle activity disappears once the underlying part or manifest changes.
* Drop several files, restart and drag them to a separate destination. Verify the source paths remain intact. Test a missing file and a path with spaces.
* Use a real microphone, camera, recorder and lock keys. Check hardware events and local pause/stop behavior. Confirm an existing Polkit agent continues to handle prompts independently.

## Common problems

**No notch.** Check `caelestia-notch status`, then an empty workspace, then `caelestia-notch ipc shelf peek`. A vertical Caelestia bar normally hides persistent content over tiled windows. Set mode to standalone to isolate host layout. Check enabled and showClock. A different shell config name needs explicit caelestia mode for theme files. The IPC launcher uses the name caelestia.

**Startup or import error.** Run doctor. Check the Qt version used by qs and the Qt selected by CMake. Rebuild after updating Qt. Use the launcher to set the local QML import path. For foreground diagnostics after stopping the notch, run `QML_IMPORT_PATH="$PWD/build" QML2_IMPORT_PATH="$PWD/build" qs -p "$PWD/shell.qml"` in the built checkout. This bypasses optional executable detection. Qt software rendering cannot display the original scene graph shaders.

**Missing icons or audio.** Check `fc-match "Material Symbols Rounded"`, `cava -v`, PipeWire and the default monitor source. CAVA is gated by active playback, visibility and battery settings. Camera detection requires readable video devices and process metadata. Key detection depends on exposed keyboard LEDs.

**Notifications stay in the corner.** This is expected until the host bridge is installed in a compatible user-owned checkout and notifApps contains a matching substring. Do not launch another notification daemon.

**No autostart.** Check [the installed login method](CAELESTIA.md#4-automatic-startup). For systemd inspect `journalctl --user -u caelestia-notch.service -b`. For XDG check that the session runs desktop entries.

**Measuring performance.** Find the exact process with `qs list -p "$HOME/.local/share/caelestia-notch/shell.qml"` (adjust for XDG_DATA_HOME). Use pidstat for idle and active CPU and RSS over a representative interval. Sample helpers separately. Use the Qt scene graph timing categories when profiling animation. A short process sample is not a frame-time benchmark.

## Local verification on December 27, 2026

Fedora 45, Hyprland 0.57.2, Qt 6.11.2 and Quickshell 0.2.1 (dacfa9d), one Wayland output at 1.2 scale. The real layer-surface run captured the original curved shoulders and the clock with artwork, countdown and stopwatch. The offscreen suite also checked the disabled watcher and re-enable scan. Simulated lock and privacy events during tests exercise presentation and priority only.

The final temporary CLI run started twice with one instance, reloaded, restarted, restored a shelved path, applied a JSON change and toggled off. The earlier attempt timed out after reload when relying on a QML quit request. The corrected launcher uses Quickshell's path-scoped kill and readiness checks. Inspection afterward showed only the original Caelestia and widget instances, with their original PIDs.

A five-second sample during the final CLI run used standalone mode with standing music and download display disabled. The main Quickshell process rose from 192 to 199 CPU ticks at 100 ticks per second, about 1.4% of one core. RSS went from 157,860 to 157,876 KiB (about 154 MiB). This short sample started three seconds after launch and excludes helper processes. RSS can include shared libraries. These figures do not characterize steady-state battery use, full-feature usage or animation frame timing.

On a single Hyprland output at scale 1.2, the installed notch passed both dashboard paths on an empty workspace. A pointer dwell on the upper lip and a separate movement to the screen edge above the clock each changed Caelestia's drawers isOpen dashboard response from 0 to 1. It stayed at 1 through the island and into the drawer and returned to 0 on leaving. Fullscreen suppressed both paths. Multiple outputs remain unverified. The Controls offscreen test covers right-click shelf opening, hiding with two entries, reopening and removal of one tile.

## Outside-click dismissal

On Hyprland, open the clock, start the stopwatch and switch tabs. Clicking inside the panel should leave it open. Click an application or empty desktop area outside the island. The panel should collapse and the stopwatch should continue. Reopen it and repeat with Music, Files and Devices. Check that Escape works and that dragging a file to another application still permits a drop.

Run `./tests/artwork.sh` in a Wayland session with ImageMagick installed to exercise the album background. The temporary click-through surface stays open at a fixed size. The test changes the artwork URL, replaces an image at the same local path, then removes the source. It checks the rendered colours without pointer input or changing the desktop player.
