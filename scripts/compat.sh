# Shared read-only probe. Never toggle a drawer during detection.
check_caelestia() {
    local api state
    api=$(timeout 3s qs ipc -c caelestia show 2>/dev/null) || {
        echo "Caelestia IPC unavailable. Auto mode will start standalone." >&2
        return 1
    }
    if ! awk '
        /^target / { drawers = ($2 == "drawers") }
        drawers && /^ +function toggle\([[:alnum:]_]+: string\): void$/ { toggle = 1 }
        drawers && /^ +function isOpen\([[:alnum:]_]+: string\): string$/ { query = 1 }
        END { exit !(query && toggle) }
    ' <<<"$api"; then
        echo "Caelestia drawers API changed. Auto mode will start standalone." >&2
        return 1
    fi
    state=$(timeout 3s qs ipc -c caelestia call drawers isOpen dashboard 2>/dev/null) || state=unknown
    if [[ $state != 0 && $state != 1 ]]; then
        echo "Unexpected dashboard response. Auto mode will start standalone." >&2
        return 1
    fi
}
