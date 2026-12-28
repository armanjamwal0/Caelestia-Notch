#!/usr/bin/python3 -S
"""Private Chromium native host and one-shot cancel client."""
import base64
import hashlib
import json
import os
from pathlib import Path
import select
import socket
import stat
import struct
import sys
import time

HERE = Path(__file__).resolve().parent
NAME = 'org.caelestia_notch.downloads'
KEY = json.loads((HERE / 'extension/manifest.json').read_text())['key']
DIGEST = hashlib.sha256(base64.b64decode(KEY)).hexdigest()[:32]
ORIGIN = 'chrome-extension://' + ''.join(chr(97 + int(x, 16)) for x in DIGEST) + '/'


def register(remove=False):
    config = Path(os.environ.get('XDG_CONFIG_HOME') or Path.home() / '.config')
    for browser in ('BraveSoftware/Brave-Browser', 'google-chrome', 'chromium'):
        directory = config / browser
        if not directory.is_dir():
            continue
        manifest = directory / 'NativeMessagingHosts' / (NAME + '.json')
        spec = dict(name=NAME, description='Caelestia-Notch download controls',
                    path=str(HERE / 'bridge.py'), type='stdio', allowed_origins=[ORIGIN])
        if manifest.is_symlink():
            continue
        if manifest.exists():
            if json.loads(manifest.read_text()) != spec:
                print('Leaving unmanaged manifest in', browser, file=sys.stderr)
                continue
            if remove:
                manifest.unlink()
        elif not remove:
            manifest.parent.mkdir(exist_ok=True)
            with manifest.open('x') as f:
                json.dump(spec, f)
    if not remove:
        print('Load unpacked extension:', HERE / 'extension')


def runtime():
    folder = Path(os.environ['XDG_RUNTIME_DIR']) / 'cn-downloads'
    folder.mkdir(mode=0o700, exist_ok=True)
    info = folder.lstat()
    if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid() or info.st_mode & 0o077:
        raise PermissionError('Expected a private user runtime directory')
    return folder


def encode(message):
    data = json.dumps(message).encode()
    return struct.pack('=I', len(data)) + data


def receive(stream):
    header = stream.read(4)
    if len(header) != 4:
        raise EOFError
    length, = struct.unpack('=I', header)
    if length > 65536:
        raise ValueError('oversize message')
    return json.loads(stream.read(length))


def host():
    # Chromium closes stdin when the last active download finishes.
    path = runtime() / (str(os.getpid()) + '.sock')
    with socket.socket(socket.AF_UNIX) as server:
        server.bind(str(path))
        server.listen(3)
        try:
            while True:
                readable, _, _ = select.select([sys.stdin.buffer, server], [], [])
                if sys.stdin.buffer in readable:
                    return
                client, _ = server.accept()
                with client, client.makefile('rb') as stream:
                    client.settimeout(3)
                    try:
                        request = receive(stream)
                        if request.get('action') not in ('list', 'cancel'):
                            continue
                        sys.stdout.buffer.write(encode(request))
                        sys.stdout.buffer.flush()
                        if not select.select([sys.stdin.buffer], [], [], 3)[0]:
                            return
                        client.sendall(encode(receive(sys.stdin.buffer)))
                    except (OSError, EOFError, ValueError):
                        continue
        finally:
            path.unlink(missing_ok=True)


def request(peer, payload, timeout):
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(timeout)
        client.connect(str(peer))
        client.sendall(encode(payload))
        with client.makefile('rb') as stream:
            return receive(stream)


def active(folder, previous):
    now = time.monotonic()
    current = {}
    for peer in folder.glob('*.sock'):
        if not peer.stem.isdecimal():
            continue
        try:
            for item in request(peer, {'action': 'list'}, 0.8).get('items', []):
                name = os.path.basename(item['target'])
                key = 'browser:' + peer.stem + ':' + str(item['id']) + ':' + item['started']
                total, done = max(0, item['total']), max(0, item['done'])
                old, stamp = previous.get(key, (done, now))
                current[key] = (done, now)
                yield dict(id=key, kind='browser', name=name, target=item['target'],
                           done=done, total=total, speed=max(0, done-old)/max(0.01, now-stamp),
                           progress=min(1, done/total) if total else -1)
        except (OSError, ValueError, KeyError, EOFError, TypeError):
            continue
    previous.clear()
    previous.update(current)


def cancel(key, target):
    prefix, pid, identifier, started = key.split(':', 3)
    if prefix != 'browser' or not pid.isdecimal() or not identifier.isdecimal() or not os.path.isabs(target):
        return 'missing'
    reply = request(runtime() / (pid + '.sock'), dict(action='cancel', target=target,
                    id=int(identifier), started=started), 4)
    return 'cancelled' if reply.get('ok') else 'changed'


if __name__ == '__main__':
    if sys.argv[1:] in (['install'], ['remove']):
        register(sys.argv[1] == 'remove')
    elif len(sys.argv) == 4 and sys.argv[1] == 'cancel':
        try:
            print(cancel(sys.argv[2], sys.argv[3]))
        except (OSError, EOFError, ValueError, KeyError):
            print('unavailable')
    elif len(sys.argv) > 1 and sys.argv[1] == ORIGIN:
        host()
    else:
        sys.exit('Unrecognized browser origin')
