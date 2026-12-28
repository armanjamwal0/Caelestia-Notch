#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
source scripts/paths.sh
for cmd in qs python3 file timeout cmake c++; do
    command -v "$cmd" >/dev/null || { echo "Missing $cmd. See README.md" >&2; exit 1; }
done
if [[ -e $dest || -L $dest ]] && ! owned; then echo "Unmanaged destination $dest" >&2; exit 1; fi
if [[ -e $link || -L $link ]] && [[ $(readlink "$link" || :) != "$dest/launch.sh" ]]; then echo "Refusing to replace $link" >&2; exit 1; fi
startup=none
if [[ $autostart != no ]] && { ! $system || [[ $autostart == yes ]]; }; then
    if ! $system && { unit_owned || systemctl --user is-active --quiet hyprland-session.target 2>/dev/null; }; then
        startup=systemd
        if [[ -e $unit || -L $unit ]] && ! unit_owned; then echo "Unmanaged unit $unit" >&2; exit 1; fi
    else
        startup=xdg
    fi
    if [[ -e $desktop || -L $desktop ]] && ! desktop_owned; then echo "Unmanaged $desktop" >&2; exit 1; fi
fi
if [[ -L $shelf_entry || -e $shelf_entry ]] && ! grep -qx 'X-Caelestia-Notch=true' "$shelf_entry"; then echo "Unmanaged $shelf_entry" >&2; exit 1; fi
if [[ -e $previous || -L $previous ]] && ! previous_owned; then echo "Unmanaged backup $previous" >&2; exit 1; fi
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel 2
mkdir -p "$data" "$bin"
stage=$(mktemp -d "$data/.notch.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mkdir -p "$stage/app/build"
cp -r shell.qml modules services components config assets launch.sh doctor.sh LICENSE ATTRIBUTION.md "$stage/app/"
mkdir "$stage/app/scripts" "$stage/app/integrations"
cp -r integrations/browser "$stage/app/integrations/"
cp scripts/compat.sh scripts/locks.py scripts/record.py scripts/transfers.py "$stage/app/scripts/"
cp -r build/NotchCore build/libnotchcore.so "$stage/app/build/"
echo Caelestia-Notch >"$stage/app/.caelestia-notch"
if git rev-parse --verify HEAD >/dev/null 2>&1; then
    git describe --always --dirty >"$stage/app/.revision"
fi
if command -v qtpaths6 >/dev/null; then qtpaths6 --qt-version >"$stage/app/.build-qt"; fi
if owned; then
    if previous_owned; then mv "$previous" "$stage/old"; fi
    mv "$dest" "$previous"
fi
if ! mv "$stage/app" "$dest"; then
    if previous_owned; then mv "$previous" "$dest"; fi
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
if ! $system; then
    cfg=${XDG_CONFIG_HOME:-$HOME/.config}/caelestia-notch
    mkdir -p "$cfg"
    cp -n config/config.json "$cfg/" || [[ -e $cfg/config.json ]]
fi
if [[ $startup == xdg ]]; then
    mkdir -p "$auto"
    cat >"$stage/autostart" <<END
[Desktop Entry]
Type=Application
Name=Caelestia Notch
Exec=env CN_LOGIN=1 "$link" start
X-Caelestia-Notch=true
END
    mv "$stage/autostart" "$desktop"
fi
if [[ $startup == systemd ]]; then
    mkdir -p "$unit_dir"
    install -m644 scripts/caelestia-notch.service "$unit"
    systemctl --user daemon-reload
    systemctl --user enable caelestia-notch.service
    if desktop_owned; then unlink "$desktop"; fi
elif [[ $autostart == no ]]; then
    disable_unit
    if desktop_owned; then unlink "$desktop"; fi
fi
echo "Installed. Login startup: $startup. Start now with $link start"
