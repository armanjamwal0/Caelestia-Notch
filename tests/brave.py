"""Test the optional host against a disposable localhost download in a fresh Brave profile."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
import json
import os
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
BRIDGE = ROOT / 'integrations/browser/bridge.py'
EXTENSION = BRIDGE.parent / 'extension'
sys.path.insert(0, str(BRIDGE.parent))
from bridge import active


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != '/test':
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header('Content-Disposition', 'attachment; filename="NotchTest.txt"')
        self.send_header('Content-Length', str(4096 * 500))
        self.end_headers()
        try:
            for _ in range(500):
                self.wfile.write(bytes(4096))
                time.sleep(0.05)
        except OSError:
            pass  # Browser cancelled the test transfer.


with tempfile.TemporaryDirectory() as temp, ThreadingHTTPServer(('127.0.0.1', 0), Handler) as http:
    Thread(target=http.serve_forever, daemon=True).start()
    folder = Path(temp)
    profile = folder / '.config/BraveSoftware/Brave-Browser'
    downloads = folder / 'Downloads'
    (profile / 'Default').mkdir(parents=True)
    downloads.mkdir()
    (folder / 'run').mkdir(mode=0o700)
    prefs = {'download': {'default_directory': str(downloads), 'prompt_for_download': False}}
    (profile / 'Default/Preferences').write_text(json.dumps(prefs))
    env = dict(os.environ, HOME=temp, XDG_RUNTIME_DIR=str(folder / 'run'),
               XDG_CONFIG_HOME=str(folder / '.config'), XDG_CACHE_HOME=str(folder / '.cache'))
    subprocess.run([BRIDGE, 'install'], env=env, check=True)
    proc = subprocess.Popen(['brave-browser', '--headless', '--no-first-run',
                             '--no-default-browser-check', '--disable-background-networking',
                             f'--user-data-dir={profile}', f'--load-extension={EXTENSION}',
                             f'--disable-extensions-except={EXTENSION}',
                             f'http://127.0.0.1:{http.server_port}/test'], env=env)
    try:
        for _ in range(50):
            time.sleep(0.2)
            jobs = list(active(folder / 'run/cn-downloads', {}))
            if not jobs:
                continue
            job, = jobs
            assert job['name'] == 'NotchTest.txt' and job['total'] == 4096 * 500
            assert job['target'] == str(downloads / 'NotchTest.txt')

            def cancel(key):
                return subprocess.check_output([BRIDGE, 'cancel', key, job['target']],
                                               env=env, text=True, timeout=6).strip()

            assert cancel(job['id'] + '-wrong-start') == 'changed'
            assert cancel(job['id']) == 'cancelled'
            time.sleep(0.8)
            assert not list(downloads.glob('*.crdownload'))
            print('Brave confirmed cancellation and cleaned up the partial file')
            break
        else:
            raise RuntimeError('Disposable download or native host did not start')
    finally:
        proc.terminate()
        proc.wait(6)
