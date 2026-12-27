#!/usr/bin/env bash
set -u
root=$(dirname "$(realpath "$0")")
result=0
for cmd in qs python3 file; do
    command -v "$cmd" || { echo "Missing required command $cmd"; result=1; }
done
for cmd in hyprctl cava inotifywait notify-send gpu-screen-recorder gh; do
    command -v "$cmd" || echo "Unavailable integration $cmd"
done
if [[ -f $root/build/NotchCore/libnotchcoreplugin.so ]]; then
    if ldd "$root/build/NotchCore/libnotchcoreplugin.so" | grep 'not found'; then result=1; fi
else
    echo 'Native plugin has not been built'
    result=1
fi
qs --version
if ! qs ipc -c caelestia show 2>/dev/null | grep -A6 '^target drawers'; then echo 'No Caelestia drawers IPC detected'; fi
if [[ -z ${WAYLAND_DISPLAY:-} || -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then echo 'Run in a Hyprland session'; fi
if ! fc-match -f '%{family}' "Material Symbols Rounded" | grep -q "Material Symbols Rounded"; then echo 'Install Material Symbols Rounded for icon glyphs'; fi
cfg=${XDG_CONFIG_HOME:-$HOME/.config}/caelestia-notch/config.json
if [[ -f $cfg ]]; then python3 -m json.tool "$cfg" >/dev/null || result=1; fi
exit "$result"
