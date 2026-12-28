"""Test PackageKit progress on a private bus without starting a real update."""
import os
import subprocess
import sys

import dbus.service
from dbus.mainloop.glib import DBusGMainLoop

if '--private' not in sys.argv:
    sys.exit(subprocess.call(['dbus-run-session', '--', sys.executable, __file__, '--private']))

DBusGMainLoop(set_as_default=True)


class Package(dbus.service.Object):
    @dbus.service.signal('org.freedesktop.DBus.Properties', signature='sa{sv}as')
    def PropertiesChanged(self, iface, props, invalid):
        pass

    @dbus.service.signal('org.freedesktop.PackageKit.Transaction', signature='uu')
    def Finished(self, result, duration):
        pass


bus = dbus.SessionBus()
owner = dbus.service.BusName('org.freedesktop.PackageKit', bus)
obj = Package(owner, '/org/freedesktop/PackageKit/transactions/1')
test = subprocess.Popen(['./tests/offscreen.sh', 'PackageTest'],
                        env=dict(os.environ, CN_TEST_BUS=os.environ['DBUS_SESSION_BUS_ADDRESS']))
while test.poll() is None:
    obj.PropertiesChanged('org.freedesktop.PackageKit.Transaction',
                          dict(Role=dbus.UInt32(22), Percentage=dbus.UInt32(45), LastPackage='example;3;x86_64;repo'), [])
    obj.Finished(1, 200)
    bus.flush()
    try:
        test.wait(timeout=0.4)
    except subprocess.TimeoutExpired:
        pass
sys.exit(test.returncode)
