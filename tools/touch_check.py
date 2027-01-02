"""Replay a touch-only session on the staged or live site in a clean Chromium
profile. The screen, DPR and insets are emulated. No game hooks or save writes.
Usage: python tools/touch_check.py local mobile
Replace "local" with the deployed site URL for a live check.
"""
import argparse
from contextlib import contextmanager
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import threading
import time

from playwright.sync_api import sync_playwright


parser = argparse.ArgumentParser()
parser.add_argument("url")
parser.add_argument("label")
parser.add_argument("--channel", choices=["chrome", "msedge", "chromium"], default="chrome")
screens = {"cutout": (844, 390, 3, 38, 18), "compact": (667, 375, 2, 0, 0), "tablet": (1024, 768, 2, 0, 20)}
parser.add_argument("--screen", choices=screens, default="cutout")
args = parser.parse_args()
out = Path("output/playwright") / Path(args.label).name
out.mkdir(parents=True, exist_ok=True)
report = {"url": args.url, "issues": [], "saves": [], "emulated": args.screen, "raf_ms": {}}
w, h, dpr, edge, bottom = screens[args.screen]
landscape = {"width": w, "height": h}
insets = {"left": edge, "right": edge, "bottom": bottom}


@contextmanager
def site():
    if args.url != "local":
        yield args.url
        return
    folder = Path(__file__).resolve().parents[1] / "build/site"
    if not (folder / "index.html").is_file():
        raise RuntimeError("Stage the web export with tools/site.py first")
    with ThreadingHTTPServer(("127.0.0.1", 0), partial(SimpleHTTPRequestHandler, directory=str(folder))) as server:
        worker = threading.Thread(target=server.serve_forever, daemon=True)
        worker.start()
        try:
            yield f"http://127.0.0.1:{server.server_port}/"
        finally:
            server.shutdown()
            worker.join()


# Read both generations from this isolated origin and use the latest revision.
READ = """async prefix=>{
 const dbs=await indexedDB.databases()
 const name=dbs.find(d=>d.name.includes("userfs"))?.name
 if(!name)return {}
 const read=q=>new Promise((ok,fail)=>{q.onsuccess=()=>ok(q.result);q.onerror=()=>fail(q.error)})
 const db=await read(indexedDB.open(name))
 try {
  const files=()=>db.transaction("FILE_DATA").objectStore("FILE_DATA")
  const keys=(await read(files().getAllKeys())).filter(k=>k.includes("/"+prefix+".")&&k.endsWith(".json"))
  if(!keys.length)return {}
  const docs=await Promise.all(keys.map(k=>read(files().get(k))))
  const newest=docs.map(d=>JSON.parse(new TextDecoder().decode(d.contents))).sort((a,b)=>b.rev-a.rev)[0]
  const {prefs,state}=JSON.parse(newest.text)
  if (prefs) return {rev:newest.rev,quality:prefs.quality,slot0:prefs.slot0}
  return {rev:newest.rev,wave:state.wave,phase:state.phase,gold:state.gold,meteor:state.skill_cd,
      towers:state.towers?.map(t=>[t.kind,t.skin,t.level])}
 } finally {db.close()}
}"""


def saved(test, name="isle_0_0"):
    end = time.monotonic() + 12
    while True:
        state = page.evaluate(READ, name)
        if state and test(state):
            report["saves"].append(state)
            return state
        if time.monotonic() > end:
            raise AssertionError(f"Unexpected {name}: {state}")
        wait(150)


def shot(name):
    page.screenshot(path=out / f"{name}.jpg", quality=88, scale="css", timeout=60000)


def sample(name):
    # Browser frame callbacks, not an in-engine FPS counter.
    report["raf_ms"][name] = page.evaluate("""async () => {
      const frame=()=>new Promise(resolve=>requestAnimationFrame(resolve))
      const ms=[]
      let last=await frame()
      for(let i=0;i<90;i++) {
        const next=await frame()
        ms.push(next-last)
        last=next
      }
      ms.sort((a,b)=>a-b)
      const p=q=>Math.round(ms[Math.ceil(q*ms.length)-1]*10)/10
      return {samples:ms.length,median:p(.5),p95:p(.95),max:p(1)}
    }""")


def ready():
    page.wait_for_function("window.wonderReady===true", timeout=180000)
    if "first_ready_seconds" not in report:
        report["first_ready_seconds"] = round(time.monotonic() - start, 3)
    wait(850)
    box = page.locator("canvas").bounding_box()
    pixels = page.locator("canvas").evaluate("c=>[c.width,c.height]")
    assert box["x"] == insets["left"] and box["width"] == landscape["width"] - insets["left"] - insets["right"], box
    assert box["height"] == landscape["height"] - insets["bottom"], box
    assert 0 < pixels[0] <= 1280 and 0 < pixels[1] <= 720, pixels
    report.update(css=box, pixels=pixels, dpr=page.evaluate("devicePixelRatio"))
    return box


def position(x, y):
    return box["x"] + x * scale, box["y"] + (y + extra) * scale


def tap(x, y, delay=240):
    page.touchscreen.tap(*position(x, y))
    wait(delay)


def drag(points, moves, cancel=False):
    def dispatch(event, coords):
        contacts = [dict(x=x, y=y, id=i) for i, (x, y) in enumerate(coords)]
        cdp.send("Input.dispatchTouchEvent", {"type": event, "touchPoints": contacts})
    dispatch("touchStart", [position(x, y) for x, y in points])
    for step in range(1, 6):
        dispatch("touchMove", [position(x + dx * step / 5, y + dy * step / 5)
                              for (x, y), (dx, dy) in zip(points, moves, strict=True)])
        wait(32)
    dispatch("touchCancel" if cancel else "touchEnd", [])
    wait(290)


def play():
    x = max(343, width * .226)
    mid = width / 2
    sample("title")
    tap(x - 100, 615)  # settings, toggle FPS to force a profile write
    tap(mid - 91, 619)
    saved(lambda s: s["quality"] == 0, "profile")
    shot("settings")
    tap(mid, 741)
    tap(x, 536, 750)
    tap(mid + 255, 90)  # last guide shelf, last row, ultimate evolution
    tap(mid - 640, 699)
    tap(mid + 634, 623)
    drag([(mid + 350, 356), (mid + 460, 356)], [(-30, 30), (30, -30)])
    shot("guide")
    tap(mid + 406, 88, 1050)
    sample("showcase")
    shot("showcase")
    tap(mid + 619, 87)
    tap(mid + 681, 90)
    tap(x, 444, 550)
    tap(376, 90)
    tap(288, 301, 950)  # map 9
    shot("maps")
    tap(275, 90, 550)
    tap(289, 697, 850)
    saved(lambda s: s["phase"] == "ready" and not s["towers"])
    tap(mid - 421, 830 + extra)
    tap(mid + 377, 76)
    drag([(mid - 568, 228)], [(0, 152)])  # browse without changing the roster
    assert page.evaluate(READ, "profile")["slot0"] == 0
    shot("roster")
    tap(mid - 568, 683)  # slot one, skin 15
    roster = saved(lambda s: s["slot0"] == 15, "profile")
    # Orbit fits extra width on narrow screens, in addition to the UI stretch.
    zoom = (900 + 2 * extra) / 900 / max(1., 1.68 * (900 + 2 * extra) / width)
    seat = (mid - 344 * zoom, 450 + 50 * zoom)
    drag([seat], [(122, 40)])
    drag([(mid - 122, 430), (mid + 122, 430)], [(-52, -42), (52, 42)])
    tap(width - 307, 44 - extra, 850)
    drag([seat], [(3, 3)], cancel=True)
    tap(*seat)
    shot("preview")
    assert page.evaluate(READ, "isle_0_0")["towers"] == []
    tap(mid + 86, 700 + extra)
    saved(lambda s: s["towers"] == [["bolt", roster["slot0"], 1]])
    tap(*seat)
    tap(width - 225, 520)
    saved(lambda s: s["towers"] == [["bolt", roster["slot0"], 2]])
    shot("upgrade")
    tap(width - 306, 629)
    tap(width - 295, 629)
    saved(lambda s: not s["towers"])
    tap(mid - 305, 824 + extra)
    tap(*seat)
    tap(*seat)
    tap(width - 86, 820 + extra, 900)
    tap(width - 74, 43 - extra)
    tap(width - 74, 43 - extra)
    tap(82, 819 + extra)
    tap(mid + 50, 370)
    tap(mid + 86, 700 + extra)
    active = saved(lambda s: s["phase"] == "active" and s["meteor"] != 0)
    sample("wave1_3x")
    shot("battle")
    page.set_viewport_size({"width": h, "height": w})
    page.locator("#rotate").wait_for(state="visible")
    paused = saved(lambda s: s["rev"] > active["rev"] and s["phase"] == "active")
    page.set_viewport_size(landscape)
    page.locator("#rotate").wait_for(state="hidden")
    wait(550)
    shot("paused")
    tap(mid, 418)  # request a higher preset just for this page
    started = time.monotonic()
    tap(mid + 3, 315)
    page.evaluate("() => new Promise(ok => requestAnimationFrame(() => requestAnimationFrame(() => ok(true))))")
    report["medium_ready_seconds"] = round(time.monotonic() - started, 3)
    high = saved(lambda s: s["quality"] == 1 and s["slot0"] == 15, "profile")
    page.reload(wait_until="domcontentloaded", timeout=120000)
    ready()
    tap(x - 100, 675)
    tap(mid - 91, 619)
    saved(lambda s: s["quality"] == 0 and s["slot0"] == 15 and s["rev"] > high["rev"], "profile")
    tap(mid, 741)
    tap(x, 426, 1100)
    reopened = saved(lambda s: s["rev"] > paused["rev"])
    assert reopened["towers"] == paused["towers"] and reopened["wave"] == paused["wave"] == 1
    tap(mid, 341)
    shot("continued")


with site() as url, sync_playwright() as pw:
    browser = pw.chromium.launch(channel=args.channel, args=["--enable-gpu", "--use-angle=d3d11"])
    report["browser"] = f"{args.channel} {browser.version}"
    page = browser.new_page(viewport=landscape, device_scale_factor=dpr, has_touch=True, is_mobile=True)
    cdp = page.context.new_cdp_session(page)
    cdp.send("Emulation.setSafeAreaInsetsOverride", {"insets": insets})
    page.on("pageerror", lambda error: report["issues"].append(str(error)))
    page.on("console", lambda msg: report["issues"].append(msg.text[:500]) if msg.type == "error" else None)
    wait = page.wait_for_timeout
    try:
        start = time.monotonic()
        page.goto(url, wait_until="domcontentloaded", timeout=120000)
        box = ready()
        scale = min(box["width"] / 1600, box["height"] / 900)
        width = box["width"] / scale
        extra = (box["height"] / scale - 900) / 2
        play()
        assert not report["issues"], report["issues"][:3]
        print("TOUCH PASS", report)
    except Exception:
        shot("failure")
        raise
    finally:
        (out / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf8")
        browser.close()
