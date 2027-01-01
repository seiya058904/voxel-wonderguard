"""After running roster.gd, run python tools/field_guide.py <output.html>."""
import base64
import json
from pathlib import Path
import re
import struct
import sys

ROOT = Path(__file__).resolve().parents[1]
rows = json.loads((ROOT / 'docs/roster.json').read_text(encoding='utf8'))
ui = ROOT / 'game/ui'
output = Path(sys.argv[1])
version = re.search(r'config/version="([\d.]+)"', (ROOT / 'game/project.godot').read_text(encoding='utf8'))[1]
assert len(rows)==16 and sum(bool(r['enemies']) for r in rows)==8, 'Regenerate docs/roster.json'
assert all(r['series'] and len(r['guards'])==(2 if r is rows[-1] else 6) and len(r['enemies']) in (0,7) for r in rows)
assert all(len(u['levels'])==5 for r in rows for u in r['guards'])

def uri(path, kind='png'):
    return 'data:image/'+kind+';base64,'+base64.b64encode(path.read_bytes()).decode()

def sheet(n,row):
    path = ui/f'lineup_{n}.png'
    cols,lines = (7,6) if row['enemies'] else (6,5)
    with path.open('rb') as source:
        width,height = struct.unpack_from('>II',source.read(24),16)
    assert width==224*cols and height==224*lines, f'Wrong atlas layout for {path}'
    return f'.skin{n}{{background-image:url("{uri(path)}");background-size:{cols*100}% {lines*100}%}}'

css = '\n'.join(sheet(n,row) for n,row in enumerate(rows))
page = (ROOT/'tools/field_guide.html').read_text(encoding='utf8')
page = page.replace('GAME_VERSION',version).replace('/*DATA*/[]',json.dumps(rows,ensure_ascii=False))
page = page.replace('/*PORTRAITS*/',css)
output.write_text(page.replace('EMBLEM_SRC',uri(ui/'emblem.svg','svg+xml')),encoding='utf8')
print(output.name, output.stat().st_size)
