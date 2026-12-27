#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
source scripts/paths.sh
owned && previous_owned || { echo "No managed pair of installations to swap." >&2; exit 1; }
if qs list -p "$dest/shell.qml" 2>/dev/null | grep '^Instance ' >/dev/null; then
    echo "Finish active timers and run caelestia-notch stop first." >&2
    exit 1
fi
stage=$(mktemp -d "$data/.notch-rollback.XXXXXXXX")
mv "$dest" "$stage/current"
if ! mv "$previous" "$dest"; then
    mv "$stage/current" "$dest"
    rmdir "$stage"
    exit 1
fi
mv "$stage/current" "$previous"
rmdir "$stage"
echo "Restored previous installation. Run caelestia-notch start."
