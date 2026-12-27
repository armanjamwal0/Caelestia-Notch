"""Observe one same-user GPU Screen Recorder file session on Linux."""
import ctypes
import json
import os
from pathlib import Path
import select
import signal
import sys
import time


def sessions():
    for proc in Path('/proc').glob('[0-9]*'):
        try:
            if proc.stat().st_uid != os.getuid():
                continue
            if (proc / 'comm').read_text().strip() != 'gpu-screen-reco':
                continue
            args = (proc / 'cmdline').read_bytes().split(b'\0')
            if b'-o' not in args or b'-r' in args:
                continue
            if not args[args.index(b'-o') + 1].startswith(b'/'):
                continue
            if (proc / 'exe').readlink().name == 'gpu-screen-recorder':
                yield int(proc.name), int((proc / 'stat').read_text().split()[21])
        except (OSError, IndexError, ValueError):
            # Process exited or is not visible to this user.
            continue


def control(action, pid, start):
    fd = os.pidfd_open(pid)
    if list(sessions()) != [(pid, start)]:
        sys.exit('Recorder changed, ignoring request')
    signal.pidfd_send_signal(fd, {'pause': signal.SIGUSR2, 'stop': signal.SIGINT}[action])


def watch():
    # Exec opens the recorder binary. Watch the legacy Caelestia state
    # directory as well, since its command creates recording.mp4 there.
    libc = ctypes.CDLL(None)
    fd = libc.inotify_init1(os.O_CLOEXEC | os.O_NONBLOCK)
    state = Path(os.environ.get('XDG_STATE_HOME') or Path.home() / '.local/state')
    binary = os.environ.get('CN_GSR')
    watched = fd >= 0 and binary and libc.inotify_add_watch(
        fd, os.fsencode(binary), 0x20 | 0x08 | 0x10  # open and close
    ) >= 0
    if fd >= 0:
        libc.inotify_add_watch(fd, os.fsencode(state / 'caelestia/record'),
                               0x100 | 0x200 | 0x40 | 0x80)  # create/delete/move
    last = None
    while True:
        found = list(sessions())
        current = found[0] if len(found) == 1 else (0, 0)
        if current != last:
            started = current[1] / os.sysconf('SC_CLK_TCK')
            elapsed = time.clock_gettime(time.CLOCK_BOOTTIME) - started if current[0] else 0
            print(json.dumps([*current, max(0, elapsed)]), flush=True)
            last = current
        # The slow rescan recovers from package upgrades and missed events.
        readable, _, _ = select.select([fd] if fd >= 0 else [], [], [],
                                        3 if current[0] or not watched else 30)
        if readable:
            os.read(fd, 65536)
            time.sleep(.15)


if __name__ == '__main__':
    if len(sys.argv) > 1:
        control(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]))
    else:
        watch()
