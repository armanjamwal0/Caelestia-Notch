#!/usr/bin/env bash
set -euo pipefail
root=$(dirname "$(realpath "$0")")
entry=$root/shell.qml
source "$root/scripts/compat.sh"
export QML_IMPORT_PATH="$root/build${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
export QML2_IMPORT_PATH="$root/build${QML2_IMPORT_PATH:+:$QML2_IMPORT_PATH}"
config=${XDG_CONFIG_HOME:-$HOME/.config}/caelestia-notch
state=${XDG_STATE_HOME:-$HOME/.local/state}/caelestia-notch
ipc() { qs ipc -p "$entry" call "$@"; }
running() { qs list -p "$entry" 2>/dev/null | grep '^Instance ' >/dev/null; }
ready() { ipc notch status >/dev/null 2>&1; }
wait_ready() {
    for attempt in {1..60}; do
        if ready; then return 0; fi
        sleep .15
    done
    echo 'Notch IPC unavailable. Check qs log and caelestia-notch doctor.' >&2
    return 1
}
start() {
    if running; then echo 'Already running'; return; fi
    [[ -f $root/build/NotchCore/libnotchcoreplugin.so ]] || { echo 'Build with ./install.sh first' >&2; exit 1; }
    umask 077
    mkdir -p "$config" "$state"
    if [[ ! -e $config/config.json ]]; then cp -n "$root/config/config.json" "$config/"; fi
    export CN_TRANSFER_WATCH=1
    export CN_CAEL=0
    if [[ ${CN_LOGIN:-0} == 1 ]]; then
        for attempt in {1..12}; do
            if check_caelestia 2>/dev/null; then export CN_CAEL=1; break; fi
            sleep 1
        done
        if [[ $CN_CAEL == 0 ]]; then echo "Caelestia not ready or incompatible. Auto mode will use standalone." >&2; fi
    elif check_caelestia; then
        export CN_CAEL=1
    fi
    export CN_CAVA="$(command -v cava || true)" CN_GSR="$(command -v gpu-screen-recorder || true)"
    export CN_WLCOPY="$(command -v wl-copy || true)"
    alarm=/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga
    if [[ -f $alarm ]] && command -v pw-play >/dev/null; then export CN_ALARM="$alarm"; fi
    export QS_NO_RELOAD_POPUP=1
    if [[ ${CN_LOGIN:-0} == 1 ]]; then exec qs -n -p "$entry"; fi
    qs -n -d -p "$entry"
    wait_ready
}
stop() {
    running || return 0
    qs kill -p "$entry"
    for attempt in {1..60}; do
        if ! running; then return 0; fi
        sleep .15
    done
    echo 'Timed out waiting for this notch to exit' >&2
    return 1
}
case ${1:-start} in
    start) start ;;
    stop) stop ;;
    restart) stop; start ;;
    reload) ipc notch reload; sleep .25; wait_ready ;;
    status) if running; then ipc notch status; else echo stopped; exit 3; fi ;;
    toggle) if running; then stop; else start; fi ;;
    doctor) exec "$root/doctor.sh" ;;
    ipc) shift; ipc "$@" ;;
    *) echo "Usage: caelestia-notch [start|stop|restart|toggle|reload|status|doctor|ipc TARGET FUNCTION ...]" >&2; exit 2 ;;
esac
