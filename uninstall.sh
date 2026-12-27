#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
source scripts/paths.sh
owned || { echo "No managed installation in $dest"; exit 1; }
if ! $system; then "$dest/launch.sh" stop; fi
if [[ $(readlink "$link" || :) == "$dest/launch.sh" ]]; then unlink "$link"; fi
if [[ -f $desktop ]] && grep -qx 'X-Caelestia-Notch=true' "$desktop"; then unlink "$desktop"; fi
if [[ -f $shelf_entry ]] && grep -qx 'X-Caelestia-Notch=true' "$shelf_entry"; then unlink "$shelf_entry"; fi
rm -rf -- "$dest"
echo 'Removed app. User configuration and shelf state preserved.'
