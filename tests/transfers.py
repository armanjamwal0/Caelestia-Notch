"""Exercise transfer reporting without a browser session or package transaction."""
from pathlib import Path
import os
import sqlite3
import sys
import tempfile
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
from transfers import Dnf, browser_sizes, package_row

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    profile = root / 'Profile 1'
    profile.mkdir()
    db = profile / 'History'
    path = str(root / 'sample.zip.crdownload')
    conn = sqlite3.connect(db)
    conn.execute('CREATE TABLE downloads (current_path TEXT, target_path TEXT, total_bytes INTEGER, state INTEGER, start_time INTEGER)')
    conn.executemany('INSERT INTO downloads VALUES (?,?,?,?,?)', [
        (path, str(root / 'sample.zip'), 8192, 0, 1),
        (path, str(root / 'old.zip'), 777, 1, 3),
        ('/unrelated', '/other', 1234, 0, 9)])
    conn.commit()
    conn.close()
    before = db.read_bytes()
    assert browser_sizes([path], [root]) == {'file:' + path: {'name': 'sample.zip', 'total': 8192}}
    assert browser_sizes(['/missing.crdownload'], [root]) == {}
    assert before == db.read_bytes()

dnf = Dnf()
for line in ['lr_download_internal: Target: Packages/a/one.rpm (-)',
             'lr_download_internal: Target: Packages/b/two.rpm (-)',
             'Transfer finished: Packages/a/one.rpm (Effective url: ignored)',
             'Downloading: https://example.invalid/two.rpm']:
    dnf.feed(f'[{os.getpid()}] DEBUG [librepo] {line}')
row, = dnf.active()
assert row['progress'] == 0.5 and row['name'] == 'two.rpm'
for line in ['transaction start, total 4', 'install stop "sample" amount 20 total 20']:
    dnf.feed(f'[{os.getpid()}] INFO RPM callback {line}')
row, = dnf.active()
assert row['progress'] == 0.25 and row['phase'] == 'Installing'
assert package_row('/t', {'Role': 22, 'Percentage': 101})['progress'] == -1
assert package_row('/t', {'Role': 22, 'Percentage': 45, 'LastPackage':'abc;3;x86_64;repo'})['progress'] == 0.45
assert package_row('/t', {'Role': 8}) is None
print('Transfer metadata checks passed')
