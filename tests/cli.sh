#!/usr/bin/env bash
# Temporary entry point, config and state. No installation or autostart.
set -euo pipefail
cd "$(dirname "$0")/.."
testroot=$(mktemp -d)
export XDG_CONFIG_HOME=$testroot/config XDG_STATE_HOME=$testroot/state XDG_CACHE_HOME=$testroot/cache
mkdir -p "$XDG_CONFIG_HOME/caelestia-notch" "$testroot/build" "$testroot/Downloads"
echo "XDG_DOWNLOAD_DIR=\"$testroot/Downloads\"" >"$XDG_CONFIG_HOME/user-dirs.dirs"
cp -r launch.sh shell.qml services components modules config scripts assets "$testroot/"
cp -r build/NotchCore build/libnotchcore.so "$testroot/build/"
echo '{"mode":"standalone","showDownloads":false,"showMusic":false}' >"$XDG_CONFIG_HOME/caelestia-notch/config.json"
run=$testroot/launch.sh
trap '"$run" stop || true; echo "Logs under $testroot"' EXIT
"$run" start
"$run" start
"$run" status
sleep 1
pid=$(qs list -p "$testroot/shell.qml" | awk '/Process ID:/ {print $3}')
test "$(wc -w <<< "$pid")" = 1
ps -p "$pid" -o pid,rss,etime,time
awk '{print "CPU ticks",$14+$15}' "/proc/$pid/stat"
getconf CLK_TCK
sleep 5
ps -p "$pid" -o pid,rss,etime,time
awk '{print "CPU ticks",$14+$15}' "/proc/$pid/stat"
"$run" ipc shelf add "$testroot/shell.qml"
sleep .5
"$run" status | grep '"shelf":1'
"$run" reload
sleep 1
"$run" restart
sleep 1
"$run" status | grep '"shelf":1'
echo '{"mode":"standalone","enabled":false}' >"$XDG_CONFIG_HOME/caelestia-notch/config.json"
sleep .6
"$run" status | grep '"enabled":false'
"$run" toggle
if "$run" status; then exit 1; fi
