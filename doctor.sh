#!/usr/bin/env bash
set -u
root=$(dirname "$(realpath "$0")")
source "$root/scripts/compat.sh"
result=0
for cmd in qs python3 file timeout; do
    command -v "$cmd" || { echo "Missing required command $cmd"; result=1; }
done
for cmd in hyprctl cava inotifywait notify-send gpu-screen-recorder wl-copy gh; do
    command -v "$cmd" || echo "Unavailable integration $cmd"
done
if [[ -f $root/build/NotchCore/libnotchcoreplugin.so ]]; then
    if ldd "$root/build/NotchCore/libnotchcoreplugin.so" | grep 'not found'; then result=1; fi
else
    echo 'Native plugin has not been built'
    result=1
fi
qs --version
if check_caelestia; then echo "Caelestia dashboard IPC compatible"; fi
if [[ -f $root/.revision ]]; then echo "Notch revision $(cat "$root/.revision")"; fi
if [[ -f $root/.build-qt ]] && command -v qtpaths6 >/dev/null; then
    current=$(qtpaths6 --qt-version)
    if [[ $current != "$(cat "$root/.build-qt")" ]]; then
        echo "Qt changed since installation. Rebuild with ./install.sh if the plugin fails to load."
    fi
fi
if [[ -z ${WAYLAND_DISPLAY:-} || -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then echo 'Run in a Hyprland session'; fi
if ! fc-match -f '%{family}' "Material Symbols Rounded" | grep -q "Material Symbols Rounded"; then echo 'Install Material Symbols Rounded for icon glyphs'; fi
cfg=${XDG_CONFIG_HOME:-$HOME/.config}/caelestia-notch/config.json
if [[ -f $cfg ]]; then python3 -m json.tool "$cfg" >/dev/null || result=1; fi
if systemctl --user is-enabled --quiet caelestia-notch.service 2>/dev/null; then
    echo "Login startup: systemd user service enabled"
elif [[ -f ${XDG_CONFIG_HOME:-$HOME/.config}/autostart/caelestia-notch.desktop || -f /etc/xdg/autostart/caelestia-notch.desktop ]]; then
    echo "Login startup: XDG entry found (requires a session autostart runner)"
else
    echo "Login startup: no enabled service or XDG entry found"
fi
exit "$result"
