#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME=$tmp XDG_CONFIG_HOME=$tmp/config XDG_RUNTIME_DIR=$tmp/run XDG_STATE_HOME=$tmp/state XDG_CACHE_HOME=$tmp/cache
export QML_IMPORT_PATH=$PWD/build QML2_IMPORT_PATH=$PWD/build QT_QPA_PLATFORM=offscreen
unset HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY CN_CAEL CN_GSR CN_CAVA CN_WLCOPY
if [[ ${1:-} != PlayerTest ]]; then export DBUS_SESSION_BUS_ADDRESS=unix:path=$tmp/no-session-bus; fi
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=$tmp/no-system-bus
mkdir -m700 -p "$tmp/run" "$tmp/state/caelestia-notch" "$tmp/config/caelestia-notch" "$tmp/Downloads"
cp -r services components modules scripts assets config "$tmp/"
cp "tests/${1:-Offscreen}.qml" "$tmp/shell.qml"
echo '{"notifApps":["runner"],"notifDuration":900,"buildWatcher":true}' >"$tmp/config/caelestia-notch/config.json"
if [[ ${1:-} == PanelTest ]]; then
    mkdir -p "$tmp/config/caelestia-notch/lyrics"
    printf '[00:00.00]one\n[00:01.25]two\n[00:03.00]three\n' >"$tmp/config/caelestia-notch/lyrics/Test - Timing.lrc"
fi
touch "$tmp/Downloads/test.crdownload"
if [[ ${1:-} == DownloadsTest ]]; then touch -d "71 days ago" "$tmp/Downloads/test.crdownload"; fi
timeout 12 qs -p "$tmp/shell.qml" >"$tmp/log" 2>&1 || { cat "$tmp/log"; exit 1; }
if [[ ${VERBOSE:-0} == 1 ]]; then cat "$tmp/log"; fi
if ! grep -qx pass "$tmp/state/caelestia-notch/report" || grep -E 'ReferenceError|TypeError|Failed assertion|Binding loop|Cannot assign|is not a type|is not defined' "$tmp/log"; then
    cat "$tmp/log"
    exit 1
fi
test -s "$tmp/shell.qml"
test -s "$tmp/config/config.json"
if [[ ${1:-} == DownloadsTest ]]; then test -s "$tmp/Downloads/finished" && test -s "$tmp/Downloads/another"; fi
if [[ ${1:-} == VisualiserTest ]]; then
    dir="$tmp/state/caelestia-notch"
    test -s "$dir/dots.png" && test -s "$dir/bars.png" || exit 1
    if cmp -s "$dir/dots.png" "$dir/bars.png"; then echo "Identical visualizers"; exit 1; fi
fi
echo "Offscreen assertions passed"
