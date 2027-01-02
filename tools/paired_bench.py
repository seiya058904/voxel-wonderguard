"""Interleave isolated baseline and candidate captures on one machine. See docs/Benchmarks.md."""
import argparse
import functools
import http.server
import json
import math
from pathlib import Path
import re
import statistics
import subprocess
import threading
import time

CASES = {
    'campaign': '0 18 17 2 360',
    'mill': '0 35 0 2 360 stress',
    'reef': '7 35 0 2 300 stress triple',
    'dense': '0 35 0 2 300 stress dense triple',
    'garden': '11 35 0 2 300 stress frontier triple',
    'tide': '10 35 0 2 300 stress frontier triple',
    'starport': '13 35 0 2 300 stress frontier triple',
    'storm': '15 35 0 2 300 stress frontier triple',
}
LOAD = ('towers', 'kills', 'start_sim', 'end_sim', 'frames', 'enemies')


def native(root, tag, scenario):
    evidence = root / 'evidence'
    evidence.mkdir(exist_ok=True)
    cmd = [args.godot, '--path', str(root / 'game'), '--audio-driver', 'Dummy',
           '--resolution', '1920x1080', '--windowed', '--position', '4800,4900',
           '--disable-vsync', '--script']
    if scenario == 'title':
        cmd += [str(Path(__file__).resolve().with_name('title_bench.gd')), '--', '--guest']
    else:
        cmd += ['res://qa/frame_bench.gd', '--', tag, *CASES[scenario].split(), 'metrics']
    startup = None
    if hasattr(subprocess, 'STARTUPINFO'):
        startup = subprocess.STARTUPINFO()
        startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
        startup.wShowWindow = subprocess.SW_HIDE
    result = subprocess.run(cmd, capture_output=True, timeout=180, cwd=root, startupinfo=startup)
    log = (result.stdout + result.stderr).decode('utf8', 'replace')
    if result.returncode or 'ERROR:' in log:
        raise RuntimeError(log[-2000:])
    if scenario == 'title':
        return {'titleSeconds': int(re.search(r'TITLE_US (\d+)', log)[1])/1e6}
    capture = json.loads((evidence / (tag + '.json')).read_text(encoding='utf8'))
    assert capture['resolution'] == [1920, 1080] and capture['renderer'] == 'forward_plus'
    r = capture['results'][0]
    return {key: r[key] for key in LOAD} | {
        'gpu': capture['gpu'], 'cpu': capture['cpu'], 'fps': r['fps'],
        'p95': r['frame_ms']['p95'], 'p99': r['frame_ms']['p99'],
        'slow': r['frames_over_16_67ms'], 'work95': r['simulation_work_ms']['p95'],
        'staticMiB': r['memory_static_mib'], 'videoMiB': r['gpu_allocated_mib'],
        'draws': r['draws']['mean'], 'triangles': r['triangles']['mean'],
        'pipelineChanges': len(r['compilations']),
    }


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def web(root, browser, pw):
    handler = functools.partial(Quiet, directory=str(root / 'build/site'))
    with http.server.ThreadingHTTPServer(('127.0.0.1', 0), handler) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        b = (pw.chromium.launch(channel='chrome', args=['--enable-gpu', '--use-angle=d3d11'])
             if browser == 'chrome' else pw.firefox.launch(executable_path=args.firefox))
        try:
            page = b.new_page(viewport={'width': 1280, 'height': 720})
            warnings, errors = [], []
            page.on('pageerror', lambda e: errors.append(str(e)))
            page.on('console', lambda m: warnings.append(m.text[:300])
                    if m.type in ('error', 'warning') else None)
            page.add_init_script("""window.gaps=[];let last=performance.now();
                requestAnimationFrame(function tick(){
                  const now=performance.now();gaps.push(now-last);last=now;
                  if(window.wonderReady!==true) requestAnimationFrame(tick);
                  else window.titleTime=now;
                })""")
            page.goto(f'http://127.0.0.1:{server.server_port}/', wait_until='domcontentloaded')
            page.wait_for_function('window.titleTime > 0', timeout=150000)
            page.wait_for_timeout(1300)
            start, intervals = page.evaluate('[titleTime, gaps]')
            intervals.sort()
            n = len(intervals)
            return {'browserVersion': b.version, 'titleSeconds': start/1000,
                    'p95': intervals[math.ceil(n*.95)-1], 'p99': intervals[math.ceil(n*.99)-1],
                    'maxGap': intervals[-1], 'over250': sum(x>250 for x in intervals),
                    'warnings': warnings, 'errors': errors}
        finally:
            b.close()
            server.shutdown()


def run(pw=None):
    rows = []
    args.out.parent.mkdir(parents=True, exist_ok=True)
    for i in range(args.rounds):
        for case in args.cases:
            pair = []
            for version in ('AB' if i%2 == 0 else 'BA'):
                root = [args.base, args.next]['AB'.index(version)].resolve()
                mark = f'pair-{case}-{i}-{version}'
                start = time.monotonic()
                row = (web(root, case, pw) if case in ('chrome','firefox') else native(root, mark, case))
                print(mark, round(time.monotonic()-start,1), row.get('titleSeconds', row.get('p99')), flush=True)
                pair.append(row)
                rows.append(dict(case=case, version=version, run=i, **row))
                args.out.write_text(json.dumps(rows,indent=2), encoding='utf8')
            if case in CASES:
                for key in LOAD:
                    if pair[0][key] != pair[1][key]:
                        raise ValueError(f'load mismatch {case}: {key} {pair[0][key]} {pair[1][key]}')
            elif any(r.get('errors') for r in pair):
                raise ValueError(f'Page error in {case}, see {args.out}')
    for case in args.cases:
        for version in 'AB':
            hits = [r for r in rows if r['version']==version and r['case']==case]
            print(case,version,{k:round(statistics.median(r[k] for r in hits),3)
                                for k,v in hits[0].items() if isinstance(v,(int,float)) and k!='run'})


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('base', type=Path)
    parser.add_argument('next', type=Path)
    parser.add_argument('out', type=Path)
    parser.add_argument('cases', nargs='+', choices=[*CASES,'title','chrome','firefox'])
    parser.add_argument('--rounds',type=int,default=3)
    parser.add_argument('--godot',default='godot')
    parser.add_argument('--firefox')
    args = parser.parse_args()
    if any(name in ('chrome','firefox') for name in args.cases):
        from playwright.sync_api import sync_playwright
        with sync_playwright() as playwright:
            run(playwright)
    else:
        run()
