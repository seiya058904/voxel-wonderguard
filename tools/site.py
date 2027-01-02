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
worlds = gzip.compress(pack.read_bytes(), compresslevel=9, mtime=0)
assert gzip.decompress(worlds) == pack.read_bytes()
(site / 'worlds.bin').write_bytes(worlds)
copy2(raw / 'index.audio.position.worklet.js', site)
# Keep only one PCM refill in flight. A stalled main thread used to receive
# one request per 128 frames, then send a burst of messages to the worklet.
# Limit normal batches to four quanta and a quarter of the ring. If the ring
# is nearly empty, request all free space even on a small device.
pcm = (raw / 'index.audio.worklet.js').read_text(encoding='utf8')
refill = """if (!this.refilling) {
                        const free = this.output.space_left();
                        const batch = Math.min(4 * chunk, this.output.buffer.length / 4);
                        if (free >= batch || this.output.data_left() < chunk) {
                            this.refilling = true;
                            this.port.postMessage({ cmd: 'read', data: free });
                        }
                    }""".replace('    ', '\t')
for before, after in (
    ("this.output = new RingBuffer(p_data[0]", "this.refilling = false;\n\t\t\tthis.output = new RingBuffer(p_data[0]"),
    ("this.output.write(p_data);", "this.output.write(p_data); this.refilling = false;"),
    ("this.port.postMessage({ 'cmd': 'read', 'data': chunk });", refill),
):
    assert pcm.count(before) == 1, f"Recheck Godot PCM driver for {before}"
    pcm = pcm.replace(before, after)
(site / 'index.audio.worklet.js').write_text(pcm, encoding='utf8')
pcm_version = hashlib.sha256(pcm.encode()).hexdigest()[:12]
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
zipped = gzip.compress(wasm, compresslevel=9, mtime=0)
assert gzip.decompress(zipped) == wasm
(site / 'engine.bin').write_bytes(zipped)
loader = (raw / 'index.js').read_text(encoding='utf8')
hook = 'preloader.loadPromise(`${loadPath}.wasm`, size, true)'
assert loader.count(hook) == 1, 'Recheck loader with this engine version'
loader = loader.replace(hook, 'window.loadWonderEngine()')
# A frozen tab may never get another main-loop iteration. Queue the same
# IDBFS flush immediately after the pause checkpoint and serialize it with
# normal engine writes. Keep Godot's own completion callback intact.
sync = """let wonderSyncError=false;
function syncWonder(){
    if (!GodotFS.is_persistent()) return;
    const previous=GodotOS._fs_sync_promise || Promise.resolve();
    GodotOS._fs_sync_promise=previous.then(()=>GodotFS.sync()).catch(error=>{
        // A synchronous IndexedDB exception skips the normal completion
        // callback, leaving the generated loader's in-flight flag set.
        GodotFS._syncing=false;
        return error || true;
    }).then(error=>{
        if (wonderSyncError!==!!error) {
            wonderSyncError=!!error;
            window.wonderSignal?.(error?"save_failed":"save_ok");
        }
        return error;
    });
}
window.wonderFlush=syncWonder;
"""
# Patch only the pinned Emscripten calls. Fail the build if the template
# changes. No global WebGL methods are overridden in the shipped game.
hooks = {
    '`${loadPath}.audio.worklet.js`': '`${loadPath}.audio.worklet.js?v=' + pcm_version + '`',
    "function _godot_js_os_fs_sync(callback)": sync + "function _godot_js_os_fs_sync(callback)",
    "GodotOS._fs_sync_promise=GodotFS.sync();": "syncWonder();",
    # The decompressor owns this exact-sized ArrayBuffer exclusively. Let
    # MEMFS adopt the pack, avoiding a second full-size copy during startup.
    "FS.writeFile(path,new Uint8Array(buffer))": 'FS.writeFile(path,new Uint8Array(buffer),{canOwn:path==="index.pck"})',
    "var program=GLctx.createProgram();": "wonderPrograms.submit(GLctx);var program=GLctx.createProgram();",
    "GLctx.shaderSource(GL.shaders[shader],source)": "wonderPrograms.source(GL.shaders[shader],source);GLctx.shaderSource(GL.shaders[shader],source)",
    "GLctx.compileShader(GL.shaders[shader])": "wonderPrograms.compile(GLctx,GL.shaders[shader])",
    "GLctx.getShaderParameter(GL.shaders[shader],pname)": "wonderPrograms.shaderParam(GLctx,GL.shaders[shader],pname)",
    "GLctx.attachShader(GL.programs[program],GL.shaders[shader])": "wonderPrograms.attach(GL.programs[program],GL.shaders[shader]);GLctx.attachShader(GL.programs[program],GL.shaders[shader])",
    "GLctx.transformFeedbackVaryings(program,vars,bufferMode)": "wonderPrograms.skip(GLctx,program);GLctx.transformFeedbackVaryings(program,vars,bufferMode)",
    "GLctx.linkProgram(program);": "program=wonderPrograms.link(GLctx,program,GL.programs);",
}
assert "GLctx.bindAttribLocation" not in loader and "GLctx.detachShader" not in loader
for before, after in hooks.items():
    assert loader.count(before) == 1, f"Recheck Emscripten loader for {before}"
    loader = loader.replace(before, after)
prelude = (base / 'website/programs.js').read_text(encoding='utf8')
(site / 'index.js').write_text(prelude + "\n;\n" + loader, encoding='utf8')
html = (base / 'website/index.html').read_text(encoding='utf8')
revision = hashlib.sha256(pack.read_bytes() + prelude.encode() + loader.encode()).hexdigest()[:12]
html = html.replace('@@CONFIG@@', json.dumps(config, ensure_ascii=False)).replace('@@REV@@', revision)
html = html.replace('@@ENGINE_BYTES@@', str(len(zipped))).replace('@@PACK_BYTES@@', str(len(worlds)))
(site / 'index.html').write_text(html, encoding='utf8')
print(f'{revision}: {len(zipped):,} engine bytes, {len(worlds):,} packed bytes ({pack.stat().st_size:,} decoded), {len(tracks)} on-demand tracks')
