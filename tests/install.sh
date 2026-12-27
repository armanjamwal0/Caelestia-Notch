#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home" XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state" XDG_RUNTIME_DIR="$tmp/run"
mkdir -p -m700 "$HOME" "$XDG_RUNTIME_DIR"
# Never contact the real user manager from installation tests.
mkdir -p "$tmp/bin"
export PATH="$tmp/bin:$PATH"
cat >"$tmp/bin/systemctl" <<'MOCK'
#!/bin/bash
echo "$*" >>"$HOME/systemctl.log"
if [[ $2 == is-active ]]; then exit "${MOCK_INACTIVE:-1}"; fi
MOCK
chmod +x "$tmp/bin/systemctl"
./install.sh --autostart
bin=$HOME/.local/bin/caelestia-notch
test -x "$bin"
entry=$XDG_DATA_HOME/applications/caelestia-notch-shelf.desktop
grep -Fxq "Exec=\"$bin\" ipc shelf peek" "$entry"
if command -v desktop-file-validate >/dev/null; then desktop-file-validate "$entry"; fi
test -f "$XDG_CONFIG_HOME/autostart/caelestia-notch.desktop"
"$bin" doctor
echo '{"compact":false}' >"$XDG_CONFIG_HOME/caelestia-notch/config.json"
touch "$XDG_DATA_HOME/caelestia-notch/test-old"
export MOCK_INACTIVE=0
./install.sh
test -f "$XDG_CONFIG_HOME/systemd/user/caelestia-notch.service"
test ! -e "$XDG_CONFIG_HOME/autostart/caelestia-notch.desktop"
grep -q 'enable caelestia-notch.service' "$HOME/systemctl.log"
grep -q false "$XDG_CONFIG_HOME/caelestia-notch/config.json"
test -f "$XDG_DATA_HOME/caelestia-notch.previous/test-old"
./rollback.sh
test -f "$XDG_DATA_HOME/caelestia-notch/test-old"
./rollback.sh
test ! -f "$XDG_DATA_HOME/caelestia-notch/test-old"
./uninstall.sh
test ! -e "$entry"
test ! -e "$XDG_CONFIG_HOME/systemd/user/caelestia-notch.service"
grep -q 'disable --now caelestia-notch.service' "$HOME/systemctl.log"
test ! -e "$XDG_DATA_HOME/caelestia-notch.previous"
test ! -e "$XDG_DATA_HOME/caelestia-notch"
test ! -L "$bin"
test -f "$XDG_CONFIG_HOME/caelestia-notch/config.json"
test ! -e "$XDG_CONFIG_HOME/autostart/caelestia-notch.desktop"
