#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export XDG_CONFIG_HOME=$tmp/cfg XDG_STATE_HOME=$tmp/state XDG_CACHE_HOME=$tmp/cache QML_IMPORT_PATH=$PWD/build
unset HYPRLAND_INSTANCE_SIGNATURE CN_CAEL CN_CAVA
mkdir -p "$tmp/state/caelestia-notch"
cp -r services modules components config scripts assets "$tmp/"
cp tests/ArtworkTest.qml "$tmp/shell.qml"
sed -i 's/readonly property string artUrl: getArtUrl(recentPlayer)/property string artUrl: ""/' "$tmp/services/Players.qml"
printf 'P3\n1 1\n255\n255 0 0\n' >"$tmp/a.ppm"
printf 'P3\n1 1\n255\n0 0 255\n' >"$tmp/b.ppm"
timeout 10 qs -p "$tmp/shell.qml" >"$tmp/log" 2>&1 &
job=$!
for i in {1..100}; do
    if [[ -s $tmp/second.png ]]; then break; fi
    sleep .05
done
printf 'P3\n1 1\n255\n0 255 0\n' >"$tmp/b.ppm"
wait "$job" || { tail -15 "$tmp/log"; exit 1; }
tail -10 "$tmp/log"
for frame in first second reused empty; do
    read -r red green blue < <(magick "$tmp/$frame.png" -format '%[fx:round(255*p{180,180}.r)] %[fx:round(255*p{180,180}.g)] %[fx:round(255*p{180,180}.b)]\n' info:)
    echo "$frame $red $green $blue"
    case "$frame" in
        first) ((red > green + 20 && red > blue + 20));;
        second) ((blue > red + 20 && blue > green + 20));;
        reused) ((green > red + 20 && green > blue + 20));;
        empty) ((red < 35 && green < 35 && blue < 35));;
    esac
done
