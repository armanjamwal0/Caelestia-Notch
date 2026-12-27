#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home" XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state" XDG_RUNTIME_DIR="$tmp/run"
mkdir -p -m700 "$HOME" "$XDG_RUNTIME_DIR"
./install.sh --autostart
bin=$HOME/.local/bin/caelestia-notch
test -x "$bin"
test -f "$XDG_CONFIG_HOME/autostart/caelestia-notch.desktop"
"$bin" doctor
echo '{"compact":false}' >"$XDG_CONFIG_HOME/caelestia-notch/config.json"
./install.sh
grep -q false "$XDG_CONFIG_HOME/caelestia-notch/config.json"
./uninstall.sh
test ! -e "$XDG_DATA_HOME/caelestia-notch"
test ! -L "$bin"
test -f "$XDG_CONFIG_HOME/caelestia-notch/config.json"
test ! -e "$XDG_CONFIG_HOME/autostart/caelestia-notch.desktop"
