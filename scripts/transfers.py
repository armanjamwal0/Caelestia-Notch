"""Read-only Linux transfer observers. Output only activity metadata."""
import ctypes
import json
import os
from pathlib import Path
import re
import select
import shutil
import sqlite3
import stat
import sys
import time

DNF_LOG = Path('/var/log/dnf5.log')
TOOLS = ('curl', 'wget', 'wget2')


def browser_sizes(paths, roots=None):
    """Query only download records for these exact partial files."""
    if roots is None:
        cfg = Path(os.getenv('XDG_CONFIG_HOME') or Path.home() / '.config')
        roots = [cfg / folder for folder in ('BraveSoftware/Brave-Browser', 'google-chrome', 'chromium')]
        for app, folder in [('com.brave.Browser', 'BraveSoftware/Brave-Browser'),
                            ('com.google.Chrome', 'google-chrome'), ('org.chromium.Chromium', 'chromium')]:
            roots.append(Path.home() / '.var/app' / app / 'config' / folder)
    result = {}
    for root in roots:
        for profile in [root / 'Default', *root.glob('Profile [0-9]*')]:
            db = profile / 'History'
            if not db.is_file():
                continue
            try:
                # No journal changes, no writes and no copies of browser data.
                conn = sqlite3.connect(db.as_uri() + '?mode=ro&immutable=1', uri=True, timeout=0)
                try:
                    for path in paths:
                        if not path.endswith('.crdownload') or not os.path.isabs(path):
                            continue
                        row = conn.execute(
                            'SELECT target_path, total_bytes FROM downloads '
                            'WHERE state=0 AND (current_path=? OR target_path=?) '
                            'ORDER BY start_time DESC LIMIT 1',
                            (path, path.removesuffix('.crdownload'))).fetchone()
                        if row:
                            result['file:' + path] = dict(name=Path(row[0]).name, total=max(0, row[1] or 0))
                finally:
                    conn.close()
            except sqlite3.Error:
                # Locked, uncommitted or incompatible records leave filesystem tracking intact.
                continue
    return result


def writers(binaries, running=None):
    """Only regular writable outputs of same-user download tools, never argv or file contents."""
    for proc in Path('/proc').glob('[0-9]*'):
        try:
            if proc.stat().st_uid != os.getuid() or os.readlink(proc / 'exe') not in binaries:
                continue
            if running is not None:
                running.add(proc.name)
            for fd in (proc / 'fd').iterdir():
                try:
                    if fd.name in ('0', '2'):
                        continue
                    metadata = fd.stat()
                    if not stat.S_ISREG(metadata.st_mode) or metadata.st_nlink == 0:
                        continue
                    flags = (proc / 'fdinfo' / fd.name).read_text().split('flags:', 1)[1].split()[0]
                    if int(flags, 8) & os.O_ACCMODE == os.O_RDONLY:
                        continue
                    path = os.readlink(fd)
                    if path.startswith('/') and time.time() - metadata.st_mtime < 60:
                        yield path, metadata.st_size
                except (OSError, IndexError, ValueError):
                    continue
        except OSError:
            continue


class Dnf:
    """Count package downloads and RPM operations separately, never as bytes."""
    def __init__(self):
        self.rows = {}

    def feed(self, line):
        match = re.search(r'\[(\d+)\] (?:DEBUG \[librepo\] |INFO RPM callback )(.+)', line)
        if not match:
            return
        pid, event = match.groups()
        job = self.rows.get(pid)
        if event.startswith('lr_download_packages: Using'):
            self.rows.pop(pid, None)
        rpm = re.match(r'(lr_download_internal: Target|Transfer finished|Downloading): (\S+\.rpm)(?: |$)', event)
        if rpm:
            action, path = rpm.groups()
            name = os.path.basename(path)
            if action.endswith('Target'):
                job = self.rows.setdefault(pid, dict(targets=set(), finished=set(), name=name))
                job['targets'].add(name)
            if job and name in job['targets']:
                job['name'] = name
                if action == 'Transfer finished':
                    job['finished'].add(name)
                job['updated'] = time.monotonic()
        start = re.match(r'transaction start, total (\d+)', event)
        if start:
            self.rows[pid] = dict(targets=set(), total=int(start[1]), done=0,
                                  name='RPM', updated=time.monotonic())
        step = re.match(r'(?:install|uninstall) (start|stop) "([^"]+)"', event)
        if step and job and 'total' in job:
            job['name'] = step[2]
            job['done'] += int(step[1] == 'stop')
            job['updated'] = time.monotonic()

    def active(self):
        for pid, row in list(self.rows.items()):
            if time.monotonic() - row['updated'] > 120 or not Path('/proc', pid).exists():
                del self.rows[pid]
                continue
            total = row.get('total', len(row['targets']))
            done = row.get('done', len(row.get('finished', ())))
            if total:
                yield dict(id='dnf:' + pid, kind='update', name=row['name'],
                           phase='Installing' if 'total' in row else 'Downloading',
                           packages=min(done, total), packageCount=total, progress=min(1, done / total))


def package_row(path, props):
    # PackageKit roles InstallPackages, UpdatePackages, DownloadPackages, UpgradeSystem.
    if props.get('Role') not in (11, 22, 25, 33):
        return None
    percent = props.get('Percentage', 101)
    return dict(id=path, kind='update', name=props.get('LastPackage', '').split(';')[0] or 'System packages',
                phase='PackageKit', progress=percent / 100 if 0 <= percent <= 100 else -1)


def watch_packages(GLib, publish):
    from gi.repository import Gio
    bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
    service = 'org.freedesktop.PackageKit'
    tx = service + '.Transaction'
    properties = {}
    def signal(connection, sender, path, interface, member, args):
        if member == 'PropertiesChanged':
            iface, updates, invalid = args.unpack()
            if iface != tx:
                return
            row = properties.setdefault(path, {})
            row.update(updates)
            for key in invalid:
                row.pop(key, None)
        elif member == 'Finished':
            properties.pop(path, None)
        elif member == 'TransactionListChanged':
            active = args.unpack()[0]
            for key in list(properties):
                if key not in active:
                    del properties[key]
        else:
            properties.clear()
        publish([row for key, props in properties.items() if (row := package_row(key, props))])
    for interface, member, arg in [('org.freedesktop.DBus.Properties', 'PropertiesChanged', tx),
                                   (tx, 'Finished', None), (service, 'TransactionListChanged', None)]:
        bus.signal_subscribe(service, interface, member, None, arg, Gio.DBusSignalFlags.NONE, signal)
    bus.signal_subscribe('org.freedesktop.DBus', 'org.freedesktop.DBus', 'NameOwnerChanged',
                         None, service, Gio.DBusSignalFlags.NONE, signal)
    return bus


class Observer:
    def __init__(self):
        self.lib = ctypes.CDLL(None)
        self.fd = self.lib.inotify_init1(os.O_NONBLOCK | os.O_CLOEXEC)
        self.stream = None
        self.dnf = Dnf()
        self.previous = {}
        self.packages = []
        self.last = None
        self.refresh()

    def refresh(self):
        self.binaries = {os.path.realpath(path) for name in TOOLS if (path := shutil.which(name))}
        for path in self.binaries:
            self.lib.inotify_add_watch(self.fd, os.fsencode(path), 0x20 | 0x10)
        try:
            if self.stream and os.path.samestat(os.fstat(self.stream.fileno()), DNF_LOG.stat()):
                return
            if self.stream:
                self.stream.close()
                self.stream = None
            self.stream = DNF_LOG.open('rb')
            self.stream.seek(0, 2)
            self.lib.inotify_add_watch(self.fd, os.fsencode(DNF_LOG), 0x02 | 0x800)
        except OSError:
            pass

    def emit(self):
        jobs = list(self.dnf.active()) + self.packages
        for path, (size, _, rate) in self.previous.items():
            jobs.append(dict(id='file:' + path, kind='terminal', name=os.path.basename(path),
                             done=size, speed=rate, progress=-1))
        if jobs != self.last:
            print(json.dumps(jobs), flush=True)
            self.last = jobs

    def scan(self):
        self.refresh()
        if self.stream:
            if os.fstat(self.stream.fileno()).st_size < self.stream.tell():
                self.stream.seek(0)
            for line in self.stream:
                if b'[librepo]' in line or b'RPM callback' in line:
                    self.dnf.feed(line.decode(errors='replace'))
        current = {}
        now = time.monotonic()
        tools = set()
        for path, size in writers(self.binaries, tools):
            old, stamp, rate = self.previous.get(path, (size, now, 0))
            if now - stamp >= 0.4:
                rate = max(0, (size - old) / (now - stamp))
                old, stamp = size, now
            current[path] = (old, stamp, rate)
        self.previous = current
        self.emit()
        return 1 if tools or self.dnf.rows else (30 if self.fd >= 0 else 3)

    def packages_changed(self, jobs):
        self.packages = jobs
        self.emit()


def main():
    observer = Observer()
    try:
        from gi.repository import GLib
    except ImportError:
        while True:
            timeout = observer.scan()
            ready, _, _ = select.select([observer.fd] if observer.fd >= 0 else [], [], [], timeout)
            if ready:
                os.read(observer.fd, 65536)
                time.sleep(0.2)
    try:
        bus = watch_packages(GLib, observer.packages_changed)
    except GLib.Error:
        print('PackageKit progress unavailable on system bus', file=sys.stderr)
    pending = None
    def tick():
        nonlocal pending
        pending = GLib.timeout_add_seconds(observer.scan(), tick)
        return False
    def wake(fd, condition):
        nonlocal pending
        os.read(fd, 65536)
        if pending:
            GLib.source_remove(pending)
            pending = None
            GLib.timeout_add(200, tick)
        return True
    if observer.fd >= 0:
        GLib.io_add_watch(observer.fd, GLib.PRIORITY_DEFAULT, GLib.IO_IN, wake)
    tick()
    GLib.MainLoop().run()


if __name__ == '__main__':
    if len(sys.argv) > 1:
        print(json.dumps(browser_sizes(sys.argv[1:])))
    else:
        main()
