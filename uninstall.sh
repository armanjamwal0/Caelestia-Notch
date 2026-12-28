#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
source scripts/paths.sh
owned || { echo "No managed installation in $dest"; exit 1; }
disable_unit
if ! $system && [[ -x "$dest/integrations/browser/bridge.py" ]]; then
    "$dest/integrations/browser/bridge.py" remove
fi
if ! $system; then "$dest/launch.sh" stop; fi
if [[ $(readlink "$link" || :) == "$dest/launch.sh" ]]; then unlink "$link"; fi
if desktop_owned; then unlink "$desktop"; fi
if [[ -f $shelf_entry ]] && grep -qx 'X-Caelestia-Notch=true' "$shelf_entry"; then unlink "$shelf_entry"; fi
if previous_owned; then rm -rf -- "$previous"; fi
rm -rf -- "$dest"
echo 'Removed app. User configuration and shelf state preserved.'
