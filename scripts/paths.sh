system=false
autostart=auto
for arg in "$@"; do
    case $arg in
        --system) system=true ;;
        --autostart) autostart=yes ;;
        --no-autostart) autostart=no ;;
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
previous=$dest.previous
previous_owned() {
    [[ -d $previous && ! -L $previous && -f $previous/.caelestia-notch && $(cat "$previous/.caelestia-notch") == Caelestia-Notch ]]
}

unit_dir=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
unit=$unit_dir/caelestia-notch.service
unit_owned() { [[ -f $unit && ! -L $unit ]] && grep -qx '# Managed by Caelestia-Notch' "$unit"; }
desktop_owned() { [[ -f $desktop && ! -L $desktop ]] && grep -qx 'X-Caelestia-Notch=true' "$desktop"; }
disable_unit() {
    if ! $system && unit_owned; then
        systemctl --user disable --now caelestia-notch.service
        unlink "$unit"
        systemctl --user daemon-reload
    fi
}
