# Keeping the notch working across updates

Keep `"mode": "auto"` in the notch configuration. The notch runs separately from Caelestia. On startup it checks the signatures of the drawers methods and reads dashboard state without opening anything. Login startup retries up to twelve times at one-second intervals between attempts. If the interface disappears or returns an unexpected value, auto mode uses standalone operation. Forcing `caelestia` bypasses that protection.

## After a Caelestia update

1. Finish active timers before restarting. Run `caelestia-notch doctor` and `caelestia-notch status`.
2. If the shell started late or was upgraded while the notch was running, use `caelestia-notch restart` once Caelestia is ready. Check the reported mode again.
3. Verify dashboard access, screen placement, track changes and outside-click dismissal. If the interface changed, leave the notch standalone until the adapter is updated. Check any optional notification bridge separately after host changes.

The checks cannot predict every change in behavior. Malformed host settings can leave the last valid layout or palette in use until corrected. A fresh process starts with defaults. Qt and Quickshell upgrades can also affect native plugin loading independently of Caelestia.

## Update the notch

From the checkout, save local changes and back up your preferences in `~/.config/caelestia-notch/config.json` first. Stop the user unit if active, then stop any manual instance. For a systemd login install use these steps.

```sh
systemctl --user stop caelestia-notch.service
caelestia-notch stop
git pull --ff-only
./tests/check.sh
./install.sh
systemctl --user start caelestia-notch.service
caelestia-notch doctor
caelestia-notch status
```

Stop on any error. For XDG startup omit both systemctl commands and use `caelestia-notch start` after installation. For manual startup add `--no-autostart` to the installer. The shortcut `./update.sh` pulls and installs without running tests. After a Qt upgrade rebuild with matching Qt development packages and a compatible Quickshell version using `./install.sh`, even if the source is unchanged.

## Recover a previous build

Stop the notch as above. Run `./rollback.sh` from the checkout and start again. The installer keeps one previous managed installation including the native library. A second rollback swaps the builds back. This leaves Git, preferences, shelf state, startup entries and system packages unchanged. A binary built for an incompatible Qt version may still need rebuilding.

## Maintain the adapter

Inspect `qs ipc -c caelestia show` and `qs ipc -c caelestia call drawers isOpen dashboard` in the running session. Compare the drawers methods against `scripts/compat.sh` and the call sites in the QML source. Update `tests/compat.sh` with the changed protocol before adjusting the probe. Test both valid responses and failure paths. Host settings and palette parsing live in `services/Config.qml` and `services/Colours.qml`, with regression checks in `tests/HostTest.qml`. Run the [desktop checks](TESTING.md) before releasing.
