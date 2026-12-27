system=false
autostart=false
for arg in "$@"; do
    case $arg in
        --system) system=true ;;
        --autostart) autostart=true ;;
        *) echo "Unknown argument $arg" >&2; exit 2 ;;
    esac
done
if $system; then
    bin=/usr/local/bin
    data=/usr/local/share
    auto=/etc/xdg/autostart
else
    bin=$HOME/.local/bin
    data=${XDG_DATA_HOME:-$HOME/.local/share}
    auto=${XDG_CONFIG_HOME:-$HOME/.config}/autostart
fi
dest=$data/caelestia-notch
link=$bin/caelestia-notch
desktop=$auto/caelestia-notch.desktop
owned() { [[ -f $dest/.caelestia-notch && ! -L $dest && $(cat "$dest/.caelestia-notch") == Caelestia-Notch ]]; }
shelf_entry=$data/applications/caelestia-notch-shelf.desktop
