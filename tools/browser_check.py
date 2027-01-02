"""Run against an actual export in a fresh browser profile. Read back only
this test context's Godot IndexedDB files. No game hooks or save injection.
First generate controls.json with res://qa/interaction_bench.gd at 1600x900.
"""
import argparse
import json
import time
from pathlib import Path
from playwright.sync_api import sync_playwright

parser = argparse.ArgumentParser()
parser.add_argument("url")
parser.add_argument("label")
parser.add_argument("--campaign", action="store_true")
parser.add_argument("--smoke", action="store_true")
parser.add_argument("--browser", choices=("chrome", "msedge", "firefox", "webkit"), default="chrome")
parser.add_argument("--executable", type=Path, help="Override the selected Playwright browser executable")
args = parser.parse_args()
folder = Path("evidence/v11") / args.label
folder.mkdir(exist_ok=True, parents=True)
routes = json.loads(Path("evidence/v11/controls.json").read_text(encoding="utf8"))["routes"]
logs = []
issues = []
visited = []
tracks = set()
intervals = []
audio_checks = []

# Emscripten's IDBFS stores each complete file in one FILE_DATA value.
READ = """async ([map,diff])=>{
 const dbs=await indexedDB.databases()
 if(!dbs.length)return {error:'no IndexedDB'}
 const db=await new Promise(resolve=>{const r=indexedDB.open(dbs.find(d=>d.name.includes('userfs'))?.name || dbs[0].name);r.onsuccess=()=>resolve(r.result)})
 if(!db.objectStoreNames.contains("FILE_DATA"))return {error:db.name, stores:[...db.objectStoreNames]}
 const obj=db.transaction('FILE_DATA','readonly').objectStore('FILE_DATA')
 const keys=await new Promise(resolve=>{const q=obj.getAllKeys();q.onsuccess=()=>resolve(q.result)})
 const seen=keys.filter(k=>k.includes('/isle_'+map+'_'+diff+'.')&&k.endsWith('.json'))
 const items=await Promise.all(seen.map(k=>new Promise(resolve=>{const q=db.transaction("FILE_DATA","readonly").objectStore("FILE_DATA").get(k);q.onsuccess=()=>resolve(JSON.parse(new TextDecoder().decode(q.result.contents)))})))
 db.close()
 if(!items.length)return {error:'no slot',keys:keys.slice(-5)}
 const best=items.sort((a,b)=>b.rev-a.rev)[0]
 const data=JSON.parse(best.text)
 const s=data.state
 return {map:s.map_id,diff:s.difficulty,phase:s.phase,life:s.lives,wave:s.wave,endless:s.endless,gold:s.gold,skill:s.skill_cd,spawned:s.spawned,towers:s.towers?.map(t=>[t.kind,t.level,t.branch,t.priority]),kills:s.kills,rev:best.rev,record:data.record}
}"""

def status(i, d=0):
    return page.evaluate(READ, [i, d])

def wait_for(i, d, test, timeout=10):
    stop = time.monotonic() + timeout
    while True:
        state = status(i, d)
        if test(state):
            return state
        if time.monotonic() > stop:
            raise RuntimeError(f"slot {i}/{d} {state}")
        wait(250)

def wait(ms):
    page.wait_for_timeout(ms)

def shot(name):
    page.screenshot(path=str(folder / (name + '.jpg')), quality=88, timeout=90000)

def click(x, y, ms=140):
    page.mouse.click(x * .8, y * .8, delay=38)
    wait(ms)

def key(code, ms=115):
    page.keyboard.press(code, delay=32)
    wait(ms)

def log(msg):
    text = f"{time.monotonic() - start:6.1f} {msg}"
    logs.append(text)
    print(text, flush=True)

def console(msg):
    if msg.type in ("error","warning"):
        issues.append(msg.text[:600])
        log(msg.text[:320])
    if "Godot Engine" in msg.text or "VoxelWonderguard" in msg.text:
        log(msg.text)

def record_frames():
    sample=page.evaluate("""()=>{let a=costs.slice(2).sort((a,b)=>a-b);return [a.length,...[.5,.95,.99,1].map(p=>a[Math.ceil(a.length*p)-1])]}""")
    log('Long browser frames [start ms, interval ms, last input] '+str(page.evaluate('window.gaps') or []))
    intervals.append(sample)
    log("rAF n/median/p95/p99/max "+str(sample))
    levels = page.evaluate("window.mixLevels")
    audio_checks.append(levels)
    log("Audio output " + str(levels))

def response(reply):
    if reply.status>=400:
        issues.append(f"{reply.status} {reply.url}")
    if "/audio/" in reply.url and reply.ok:
        tracks.add(reply.url.split("/")[-1])

def boot():
    page.wait_for_function("window.wonderReady===true",timeout=145000)
    wait(1200)
    log("ready " + page.title())

def guide():
    click(360,536,1200)
    click(690,710)
    click(1434,623,300)
    shot("guide")
    click(673,90)
    click(934,90)
    click(832,700,230)
    key("Enter",1000)
    shot("boss")
    key("Escape",350)
    key("Escape",520)

def matrix():
    guide()
    for i in ([7] if args.smoke else range(len(routes))):
        for d in ([0] if args.smoke else range(3)):
            click(362, 444 if not visited else 518,450)
            click(275+101*(i//6),90,240)
            click(287,165+68*(i%6),750)
            if d==0:shot(f"map-{i}")
            click(194+128*d,569)
            key("Enter",830)
            key("1")
            # Keep the upgraded tower away from the spawn. At the entry
            # gate it can kill the last target between F and the mouse click.
            site=min(routes[i],key=lambda t:(t["x"]-800)**2+(t["y"]-450)**2)
            x,y=site["x"],site["y"]
            click(x,y,230)
            click(x,y,190)
            key("u",200)
            key("Escape")
            key("Space",1100)
            key("f")
            click(850,370,790)
            key("p",280)
            state=wait_for(i,d,lambda s:s.get("phase")=="active" and s.get("spawned",0)>0 and s.get("towers") and s["towers"][0][1]==2)
            log(state)
            assert state["map"]==i and state["diff"]==d and state['skill']!=0
            visited.append(state)
            if d==0:shot(f"pause-{i}")
            click(800,649,520)
    record_frames()
    page.reload(timeout=90000)
    boot()
    shot("reopen")
    key("Enter",1300)
    shot("continued")
    key("Space",950)
    shot("resumed")
    key("p")
    old=visited[-1]
    current=wait_for(old["map"],old["diff"],lambda s:s.get("rev",0)>old["rev"])
    assert current["wave"]==1 and current["towers"]==old["towers"] and current["spawned"]>=old["spawned"]
    log(f"RESUMED {current}")
    log(f"MATRIX PASS {len(visited)}")

def campaign():
    key("Enter",700)
    key("Enter",1000)
    key("x")
    key("x")
    seats=routes[0]
    for wave in range(1,21):
        current=wait_for(0,0,lambda s:s.get("phase")=="ready" and s["wave"]==wave-1,40)
        log(current)
        budget=current["gold"]
        ranks=[item[1] for item in current["towers"]]
        for t in seats[len(ranks):min(6,wave+1)]:
            price=t["prices"][0]
            if budget<price:break
            key(str(t["key"]))
            click(t["x"],t["y"])
            ranks.append(1)
            budget-=price
            if t["kind"] in ["sun","bolt"]:
                click(t["x"],t["y"]-7)
                click((28 if t["x"]>800 else 1177)+223,384)
                key("Escape")
        for rank in range(2,5):
            for n,level in enumerate(ranks):
                t=seats[n]
                price=t["prices"][rank-1]
                if level!=rank-1 or price>budget:continue
                click(t["x"],t["y"]-7)
                if rank<4:key("u")
                else:click((28 if t["x"]>800 else 1177)+198,392+84*t["branch"])
                key("Escape")
                budget-=price
                ranks[n]=rank
        key("Space",230)
        active=wait_for(0,0,lambda s:s.get("wave")==wave and s.get("phase")=="active")
        assert [item[1] for item in active["towers"]]==ranks, (active,ranks)
        if wave in [1,5,10,15,20]:
            wait(2800)
            shot(f"wave{wave}")
            key("f")
            click(735,376)
    final=wait_for(0,0,lambda s:s.get("phase")=="victory",50)
    log(final)
    wait(2250)
    shot("victory")
    click(800,588,520)
    key("Space",1800)
    shot("endless")
    key("p",450)
    endless=wait_for(0,0,lambda s:s.get("endless") and s.get("wave")==21 and s["spawned"]>0)
    log(f"ENDLESS PASS {endless}")
    visited.extend([final,endless])

with sync_playwright() as pw:
    start=time.monotonic()
    launch = {"headless": True}
    if args.executable:
        launch["executable_path"] = str(args.executable)
    if args.browser in ("chrome", "msedge"):
        if not args.executable:
            launch["channel"] = args.browser
        browser = pw.chromium.launch(args=["--enable-gpu","--use-angle=d3d11"], **launch)
    else:
        browser = getattr(pw, args.browser).launch(**launch)
    log(args.browser+" "+browser.version)
    page=browser.new_page(viewport={"width":1280,"height":720})
    page.on("console",console)
    page.on("pageerror",lambda e: issues.append(str(e)))
    page.on("response",response)
    # Observe the game mix before it reaches the device. Leave the output,
    # game volume and autoplay state alone. No microphone or system capture.
    page.add_init_script("""(() => {
      const seen = new WeakSet(), probes = []
      const states = window.mixLevels = []
      const connect = AudioNode.prototype.connect
      AudioNode.prototype.connect = function(dest, ...rest) {
        const value = connect.call(this, dest, ...rest)
        if (dest === this.context.destination && !seen.has(this)) {
          seen.add(this)
          const meter = this.context.createAnalyser()
          meter.fftSize = 512
          connect.call(this, meter, rest[0] || 0)
          const stats = {samples:0, active:0, peak:0, state:this.context.state}
          probes.push([meter,new Float32Array(meter.fftSize),stats])
          states.push(stats)
        }
        return value
      }
      setInterval(() => {
        for (const [meter,data,stats] of probes) {
          stats.state = meter.context.state
          if (stats.state !== 'running') continue
          meter.getFloatTimeDomainData(data)
          let peak = 0
          for (const x of data) peak = Math.max(peak,Math.abs(x))
          stats.samples++
          if (peak > .0001) stats.active++
          stats.peak = Math.max(stats.peak,peak)
        }
      }, 200)
    })()""")
    page.add_init_script("""window.costs=[];window.gaps=[];let then=0,last="boot"
    addEventListener("keydown",e=>last=e.code,true)
    addEventListener("pointerdown",e=>last=[e.clientX,e.clientY],true)
    function mark(t){
        if(window.wonderReady&&then>0){
            if(costs.length>1&&t-then>=100&&gaps.length<60)gaps.push([Math.round(then),Math.round(t-then),last])
            costs.push(t-then)
        }
        then=t
        requestAnimationFrame(mark)
    }
    requestAnimationFrame(mark)""")
    try:
        page.goto(args.url,timeout=120000,wait_until="domcontentloaded")
        shot("splash")
        boot()
        shot("home")
        if args.campaign:campaign()
        else:matrix()
        log("Audio "+str(sorted(tracks)))
        assert len(tracks)>=3, "Theme or ambience requests missing"
        assert any(meter['active'] for meter in page.evaluate("window.mixLevels")), "No non-silent game mix"
        log("PASS" if not issues else issues[:5])
        assert not issues
    except Exception:
        shot("failure")
        raise
    finally:
        record_frames()
        (folder/"report.json").write_text(json.dumps(dict(events=logs,issues=issues,slots=visited,raf=intervals,audio=sorted(tracks),mix=audio_checks),ensure_ascii=False,indent=2),encoding="utf8")
        browser.close()
