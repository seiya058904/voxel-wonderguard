"""Stage the single-threaded Godot export for a subdirectory on GitHub Pages."""
from pathlib import Path
from shutil import copy2, copytree
import gzip
import json
import re
import hashlib

base = Path(__file__).resolve().parents[1]
raw = base / 'build/web'
site = base / 'build/site'
site.mkdir(parents=True, exist_ok=True)
settings = re.search(r'const GODOT_CONFIG = (.+);', (raw / 'index.html').read_text(encoding='utf8'))
config = json.loads(settings[1])
assert not config['gdextensionLibs'] and 'GODOT_THREADS_ENABLED = false' in (raw / 'index.html').read_text(encoding='utf8')
pack = raw / 'index.pck'
assert 20_000_000 < pack.stat().st_size < 51_000_000, 'Check web audio exclusions and baked islands'
# Load the pack directly from the decoded stream into the engine's virtual
# filesystem. Only the compressed copy is sent to Pages.
worlds = gzip.compress(pack.read_bytes(), compresslevel=7, mtime=0)
assert gzip.decompress(worlds) == pack.read_bytes()
(site / 'worlds.bin').write_bytes(worlds)
for file in raw.glob('*.worklet.js'):
    copy2(file, site / file.name)
copy2(raw / 'index.icon.png', site / 'icon.png')
copy2(base / 'docs/media/cover.jpg', site)
copytree(base / 'licenses', site / 'licenses', dirs_exist_ok=True)
copy2(base / 'LICENSE', site / 'licenses/Project.txt')
audio = site / 'audio'
audio.mkdir(exist_ok=True)
tracks = list((base / 'game/audio').glob('*.ogg'))
assert len(tracks) == 23
for track in tracks:
    copy2(track, audio)
# Pages cannot set a per-file Content-Encoding header. Stream-decompress
# the official engine binary in the browser without hosting a second copy.
wasm = (raw / 'index.wasm').read_bytes()
zipped = gzip.compress(wasm, compresslevel=7, mtime=0)
assert gzip.decompress(zipped) == wasm
(site / 'engine.bin').write_bytes(zipped)
loader = (raw / 'index.js').read_text(encoding='utf8')
hook = 'preloader.loadPromise(`${loadPath}.wasm`, size, true)'
assert loader.count(hook) == 1, 'Recheck loader with this engine version'
loader = loader.replace(hook, 'window.loadWonderEngine()')
(site / 'index.js').write_text(loader, encoding='utf8')
html = (base / 'website/index.html').read_text(encoding='utf8')
revision = hashlib.sha256(pack.read_bytes()).hexdigest()[:12]
html = html.replace('@@CONFIG@@', json.dumps(config, ensure_ascii=False)).replace('@@REV@@', revision)
html = html.replace('@@ENGINE_BYTES@@', str(len(zipped))).replace('@@PACK_BYTES@@', str(len(worlds)))
(site / 'index.html').write_text(html, encoding='utf8')
print(f'{revision}: {len(zipped):,} engine bytes, {len(worlds):,} packed bytes ({pack.stat().st_size:,} decoded), {len(tracks)} on-demand tracks')
