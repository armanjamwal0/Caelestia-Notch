#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
source scripts/paths.sh
for cmd in qs python3 file cmake c++; do
    command -v "$cmd" >/dev/null || { echo "Missing $cmd. See README.md" >&2; exit 1; }
done
if [[ -e $dest || -L $dest ]] && ! owned; then echo "Unmanaged destination $dest" >&2; exit 1; fi
if [[ -e $link || -L $link ]] && [[ $(readlink "$link" || :) != "$dest/launch.sh" ]]; then echo "Refusing to replace $link" >&2; exit 1; fi
if $autostart && [[ -e $desktop ]] && ! grep -qx 'X-Caelestia-Notch=true' "$desktop"; then echo "Unmanaged $desktop" >&2; exit 1; fi
if [[ -L $shelf_entry || -e $shelf_entry ]] && ! grep -qx 'X-Caelestia-Notch=true' "$shelf_entry"; then echo "Unmanaged $shelf_entry" >&2; exit 1; fi
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel 2
mkdir -p "$data" "$bin"
stage=$(mktemp -d "$data/.notch.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mkdir -p "$stage/app/build"
cp -r shell.qml modules services components config assets launch.sh doctor.sh LICENSE ATTRIBUTION.md "$stage/app/"
mkdir "$stage/app/scripts"
cp scripts/locks.py scripts/record.py "$stage/app/scripts/"
cp -r build/NotchCore build/libnotchcore.so "$stage/app/build/"
echo Caelestia-Notch >"$stage/app/.caelestia-notch"
if owned; then mv "$dest" "$stage/old"; fi
if ! mv "$stage/app" "$dest"; then
    if [[ -d $stage/old ]]; then mv "$stage/old" "$dest"; fi
    exit 1
fi
ln -sfn "$dest/launch.sh" "$link"
mkdir -p "$data/applications"
cat >"$stage/shelf.desktop" <<END
[Desktop Entry]
Type=Application
Name=Notch File Shelf
Comment=Temporarily show or hide the Caelestia-Notch drop shelf
Icon=folder
Exec="$link" ipc shelf peek
Terminal=false
Categories=Utility;
X-Caelestia-Notch=true
END
mv -T "$stage/shelf.desktop" "$shelf_entry"
if $autostart; then
    mkdir -p "$auto"
    cat >"$stage/autostart" <<END
[Desktop Entry]
Type=Application
Name=Caelestia Notch
Exec="$link" start
X-Caelestia-Notch=true
END
    mv "$stage/autostart" "$desktop"
fi
if ! $system; then
    cfg=${XDG_CONFIG_HOME:-$HOME/.config}/caelestia-notch
    mkdir -p "$cfg"
    cp -n config/config.json "$cfg/" || [[ -e $cfg/config.json ]]
fi
echo "Installed. Run $link start"
