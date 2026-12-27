"""Generate a conservative static dependency closure from two local source trees."""
from collections import defaultdict, deque
from pathlib import Path
import re
import sys

novae, stock = map(Path, sys.argv[1:3])
index = defaultdict(set)
sources = {}
for file in novae.rglob('*'):
    if file.suffix not in {'.hpp', '.cpp', '.qml', '.frag', '.vert', '.js'}:
        continue
    rel = file.relative_to(novae)
    sources[rel] = file.read_text()
    if file.suffix == '.qml':
        index[file.stem].add(rel)
    elif file.suffix == '.hpp':
        for name in re.findall(r'\b(?:class|struct)\s+(\w+)\s*(?=[:{])', sources[rel]):
            index[name].add(rel)
        for name in re.findall(r'QML_NAMED_ELEMENT\((\w+)\)',sources[rel]):
            index[name].add(rel)

roots = ['modules/notch/', 'modules/polkit/', 'plugin/src/Caelestia/Blobs/']
queue = deque(f for f in sources if any(str(f).startswith(p) for p in roots))
for name in ('modules/drawers/ContentWindow.qml','modules/drawers/Interactions.qml',
             'modules/drawers/Regions.qml','modules/nexus/pages/panels/NotchPanel.qml',
             'plugin/src/Caelestia/Config/notchconfig.hpp','plugin/src/Caelestia/Config/tokens.hpp',
             'plugin/src/Caelestia/Services/downloads.hpp','plugin/src/Caelestia/Services/recorder.hpp'):
    queue.append(Path(name))
graph = {}
while queue:
    path = queue.popleft()
    if path in graph:
        continue
    text = sources[path]
    refs = set()
    if path.suffix == '.qml':
        imports = set(re.findall(r'^import qs\.([\w.]+)',text,re.M))
        dirs = {path.parent} | {Path(i.replace('.','/')) for i in imports}
        for token in set(re.findall(r'\b[A-Z]\w*(?=\.|\s*\{|\s+\w+\b)', re.sub(r'//.*','',text))):
            for target in index[token]:
                if target.parent in dirs or target.suffix == '.hpp':
                    refs.add(target)
        for dynamic in re.findall(r'["\']([\w./]+\.qml)["\']',text):
            candidate = (novae / path.parent / dynamic).resolve().relative_to(novae.resolve())
            if candidate in sources:
                refs.add(candidate)
    elif path.suffix in {'.cpp','.hpp'}:
        refs.add(path.with_suffix('.cpp'))
        refs.add(path.with_suffix('.hpp'))
        for header in re.findall(r'#include "([^"]+)"',text):
            for folder in [path.parent, Path('plugin/src/Caelestia'),Path('plugin/src')]:
                full = (novae / folder / header).resolve()
                if full.is_relative_to(novae.resolve()):
                    refs.add(full.relative_to(novae.resolve()))
    graph[path] = (refs & sources.keys()) - {path}
    queue.extend(sorted(graph[path]))

print('# Upstream source closure\n')
print('Generated with `python3 scripts/closure.py NOVAE CAELESTIA`. Same path indicates a candidate for comparison. It does not imply compatible behavior or an exported IPC contract. This includes siblings pulled in through shared drawers and services. Names, local C++ includes and literal QML URLs are conservative approximations. Dynamic plugin registrations, type aliases, generated code, QML attached properties and external packages need the accompanying manual review.\n')
print('| Novae file | Caelestia comparison | Direct local references |')
print('|---|---|---|')
for path in sorted(graph):
    match = stock / path
    status = 'Absent' if not match.is_file() else 'Identical' if match.read_text() == sources[path] else 'Different'
    print('|',path,'|',status,'|',', '.join(map(str,sorted(graph[path]))) or '—','|')
