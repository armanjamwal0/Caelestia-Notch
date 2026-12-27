"""Exercise the picker with three isolated MPRIS services on a private test bus."""
import subprocess
import sys

import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

DBusGMainLoop(set_as_default=True)


class Player(dbus.service.Object):
    def __init__(self, identity, playing):
        self.identity = identity
        self.playing = playing
        bus = dbus.SessionBus(private=True)
        name = dbus.service.BusName("org.mpris.MediaPlayer2." + identity, bus)
        super().__init__(name, "/org/mpris/MediaPlayer2")

    @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="s", out_signature="a{sv}")
    def GetAll(self, interface):
        if interface == "org.mpris.MediaPlayer2":
            return dict(Identity=self.identity, CanQuit=False, CanRaise=False,
                        HasTrackList=False, SupportedMimeTypes=dbus.Array([], "s"),
                        SupportedUriSchemes=dbus.Array([], "s"))
        return dict(PlaybackStatus="Playing" if self.playing else "Paused",
                    Metadata=dbus.Dictionary({"xesam:title": self.identity}, signature="sv"),
                    Rate=1.0, MinimumRate=1.0, MaximumRate=1.0, CanControl=True,
                    CanPlay=True, CanPause=True, CanGoNext=False, CanGoPrevious=False,
                    CanSeek=False)


if __name__ == "__main__":
    if "--private" not in sys.argv:
        sys.exit(subprocess.call(["dbus-run-session", "--", sys.executable, __file__, "--private"]))
    players = [Player("Brave", True), Player("Spotify", False), Player("kdeconnect", False)]
    loop = GLib.MainLoop()
    test = subprocess.Popen(["./tests/offscreen.sh", "PlayerTest"])

    def finished():
        if test.poll() is None:
            return True
        loop.quit()
        return False

    GLib.timeout_add(100, finished)
    loop.run()
    sys.exit(test.returncode)
