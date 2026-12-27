#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
testroot=$(mktemp -d)
export XDG_CONFIG_HOME=$testroot/config XDG_STATE_HOME=$testroot/state XDG_CACHE_HOME=$testroot/cache
export QML_IMPORT_PATH=$PWD/build QML2_IMPORT_PATH=$PWD/build
mkdir -p "$XDG_CONFIG_HOME/caelestia-notch" "$XDG_STATE_HOME/caelestia-notch"
cp -r shell.qml services components modules config scripts assets "$testroot/"
cp config/config.json "$XDG_CONFIG_HOME/caelestia-notch/"
echo "$testroot"
sed -i '/^    id: root$/a\    Timer { interval: 2600; running: true; onTriggered: { console.warn("geometry",root.span,root.bodyHeight,n.emptyWorkspace,n.clientsKnown,n.fullscreen,root.active); root.grabToImage(r => r.saveToFile(Config.state+"/sample.png")) } }' "$testroot/modules/notch/Island.qml"
timeout 12 qs -p "$testroot/shell.qml" >"$testroot/run.log" 2>&1 &
job=$!
trap 'cat "$testroot/run.log"; wait "$job" || true' EXIT
sleep 2
call() { qs ipc -p "$testroot/shell.qml" call "$@"; }
call notch status
call notch timer 90
call notch stopwatch
sleep 2.5
call notch status
call notch resetTimer
call notch resetStopwatch
call notch quit
