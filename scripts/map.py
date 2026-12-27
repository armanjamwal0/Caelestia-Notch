import re,sys,pathlib
base=pathlib.Path(sys.argv[1])
for pattern in ['modules/notch/*.qml','services/*.qml','components/widgets/ShelfTile.qml','components/*Anim.qml','modules/polkit/*.qml']:
 for f in sorted(base.glob(pattern)):
    src=f.read_text()
    refs=set(re.findall(r'\b[A-Z]\w*\.\w+(?:\.\w+)*|\b[A-Z]\w*(?=\s*\{)',src))
    print('\n###',f.relative_to(base),'\n\n',', '.join(sorted(refs)))
