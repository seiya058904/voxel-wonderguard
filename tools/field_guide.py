"""Make an offline, single-file companion from the atlas used by the game."""
import base64
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
rows = json.loads((ROOT / 'docs/roster.json').read_text(encoding='utf8'))
ui = ROOT / 'game/ui'
output = Path(sys.argv[1])
assert all(len(r['guards'])==6 and len(r['enemies'])==7 for r in rows)
assert len(rows)==8
def uri(path, kind='png'):
    return 'data:image/'+kind+';base64,'+base64.b64encode(path.read_bytes()).decode()
atlas = [uri(ui/f'lineup_{n}.png') for n in range(len(rows))]
css = '\n'.join(f'.skin{n}{{background-image:url("{url}")}}' for n,url in enumerate(atlas))
page = (ROOT/'tools/field_guide.html').read_text(encoding='utf8')
page = page.replace('/*PORTRAITS*/',css).replace('/*DATA*/[]',json.dumps(rows,ensure_ascii=False))
output.write_text(page.replace('EMBLEM_SRC',uri(ui/'emblem.svg','svg+xml')),encoding='utf8')
print(output.name, output.stat().st_size)
