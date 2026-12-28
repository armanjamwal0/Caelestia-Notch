# Use Caelestia-Notch with Caelestia Shell

Run the notch as a second Quickshell process in your existing Hyprland session. Keep your current Caelestia bar, launcher and dashboard. The installer leaves your Caelestia and Hyprland configuration files alone.

## 1. Prepare your session

Start Caelestia normally. Check the [build dependencies for your distribution](../README.md#build-and-install). The native renderer needs the Qt development files matching your Quickshell installation. Install Material Symbols Rounded for icons.

Run these checks in a terminal inside Hyprland.

```sh
qs list
qs ipc -c caelestia call drawers isOpen dashboard
```

The second command should print `0` for closed or `1` for open. If it fails, check that Caelestia is running under the configuration name `caelestia`. The notch can still run standalone.

## 2. Install and start

```sh
git clone https://github.com/armanjamwal0/Caelestia-Notch.git
cd Caelestia-Notch
./install.sh
export PATH="$HOME/.local/bin:$PATH"
caelestia-notch doctor
caelestia-notch start
caelestia-notch status
```

The default installation is per user. If your terminal cannot find the launcher in a new session, use `~/.local/bin/caelestia-notch` or add that directory to your shell’s PATH.

Look for `"mode":"caelestia"` and `"enabled":true` in the status output. Auto mode checks for Caelestia’s drawers interface at startup. If Caelestia started later, run `caelestia-notch restart` after finishing any active timers.

## 3. Try it without more commands

1. Switch to an empty workspace and look at the top centre. Fullscreen hides the island. Tiled windows can hide the clock with a side bar or an active-window label.
2. Hover briefly over the top quarter of the island. Move down into the dashboard and away to dismiss it. This follows Caelestia’s dashboard hover setting.
3. Click the clock lower down to open Home. Select Stopwatch, press **Start**, then close the panel. Click the activity ring to return. If you enabled `showTimer`, the clock opens the combined timing controls.
4. Right-click the clock, drop a local file onto the shelf and right-click the clock again to hide it. Reopen it to find your file. Right-click the tile to remove its reference. The source file stays in place.
5. Play a track in an MPRIS player and click its artwork. With CAVA installed, click the [visualizer](../README.md#music-visualizer) to switch between dots and bars. Set `notchVisualiserOnBattery` to `true` for continuous animation while unplugged. See [all features](../README.md#features) for other activities and requirements.

### Music sources and device changes

Click the album cover. When several MPRIS players have media, click the left or right arrow beside the source name to select a player. Choose **Auto** to return to automatic switching. If the phone is missing, check that KDE Connect exposes phone playback on the computer. The optional command `playerctl -l` lists the players visible to MPRIS. Selection changes the controls and metadata. It does not move audio between devices.

Connecting or removing laptop power briefly shows a ring, the battery percentage and the power change. Connecting a Bluetooth device shows its name. Use `showBattery`, `showBluetooth` and `deviceDuration` in the notch settings to adjust these indicators.

### Fullscreen shelf

Search your launcher for **Notch File Shelf** before dragging a file. The notch must be running. Drop files onto the revealed shelf. Open it again to drag a tile into another app. A hidden island has no input area and cannot detect a drag by itself.

If your launcher is unavailable during fullscreen, you can optionally assign a free shortcut in your own Hyprland configuration. For Lua configurations, the following example uses Super + Shift + D. Check for conflicts first. The installer does not add a keybinding.

```lua
hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("caelestia-notch ipc shelf peek"))
```

## 4. Automatic startup

Per-user installs enable login startup by default. Run `caelestia-notch doctor` to see which method is installed.

- With an active `hyprland-session.target`, systemd starts the notch on each Hyprland login. Check with `systemctl --user is-enabled caelestia-notch.service`.
- Otherwise the installer writes an XDG desktop entry. A session without an XDG runner or the systemd target needs its own startup command, `caelestia-notch start`, after Caelestia.

To re-enable an installed systemd unit for this session and future logins, run the following once.

```sh
systemctl --user enable --now caelestia-notch.service
```

If the unit is missing because you installed an older release or used `--no-autostart`, finish active timers, stop the notch and run `./install.sh --autostart` from the updated checkout inside Hyprland. Check the startup method printed by the installer before using systemctl.

Use only one method. Remove any duplicate startup command you previously added yourself. Stopping the notch leaves login startup enabled. To turn it off, stop the notch and reinstall with `./install.sh --no-autostart`. Include that flag on future updates too.

## 5. Adjust preferences

Edit `~/.config/caelestia-notch/config.json` in your preferred text editor. With a custom XDG_CONFIG_HOME, use its `caelestia-notch` directory. Merge the keys you want into the existing JSON object. This example keeps the clock and music visible where workspace rules allow and pauses the standing visualizer on battery.

```json
{
  "mode": "auto",
  "align": "center",
  "compact": true,
  "showClock": true,
  "showMusic": true,
  "visualiserStyle": "dots",
  "notchVisualiserOnBattery": false
}
```

Changes reload automatically. See [every default](../config/config.json). For independent use set `mode` to `standalone`. To forward notifications or synchronize per-monitor drawer state, read the [optional bridge instructions](INTEGRATION.md). Ordinary dashboard hover works without the bridge.

## Update or remove

See [maintenance and rollback](MAINTENANCE.md) for compatibility checks. From the cloned directory, finish any timers, then run the following to update.

```sh
caelestia-notch stop
./update.sh
caelestia-notch start
```

To uninstall, run `caelestia-notch stop` followed by `./uninstall.sh`. Remove any startup command you added manually. Settings and saved shelf references remain in your XDG configuration and state directories. No other Quickshell process needs to be stopped.

See [troubleshooting](TESTING.md#common-problems) for missing icons, build errors and activity detection.
