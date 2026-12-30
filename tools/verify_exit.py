"""Repeat the catalogue and exit path in fresh, isolated Godot processes."""
import argparse
import json
from pathlib import Path
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]


def run(args):
    dest = ROOT / 'evidence' / args.output
    dest.mkdir(parents=True, exist_ok=True)
    engine = Path(args.godot).resolve()
    # Track the actual renderer process on Windows, not the console wrapper.
    if engine.name.endswith('_console.exe'):
        runtime = engine.with_name(engine.name.replace('_console.exe', '.exe'))
        if runtime.exists():
            engine = runtime
    results = []
    for n in range(args.runs):
        renderer = args.driver[n % len(args.driver)]
        test = 'drain_test' if n == 0 else 'reel_check'
        size = ['1280x720', '1440x810', '1200x675'][n % 3]
        log = dest / ('%02d-%s.log' % (n,renderer))
        command = [str(engine), '--path',str(ROOT/'game'), '--windowed','--position','2200,80',
                   '--resolution',size,'--disable-vsync','--audio-driver','Dummy','--rendering-driver',
                   renderer,'--log-file',str(log),'--script','res://qa/'+test+'.gd','--',
                   args.output,'fast']
        now = time.monotonic()
        child = subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            code = child.wait(timeout=args.timeout)
        except subprocess.TimeoutExpired:
            child.kill()
            child.wait()
            code = -1
        body = log.read_text(encoding='utf-8',errors='replace') if log.exists() else ''
        marker = 'DRAIN ' if n == 0 else 'REEL CHECK PASSED'
        good = code == 0 and marker in body and not any(token in body for token in
                          ('ERROR:', 'Leaked instance', 'still in use at exit','FAIL '))
        record = dict(run=n,script=test,renderer=renderer,size=size,seconds=round(time.monotonic()-now,3),
                      code=code,checks_and_exit=good)
        print(json.dumps(record),flush=True)
        results.append(record)
        (dest/'result.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
        if not good:
            break
    return len(results)==args.runs and all(i['checks_and_exit'] for i in results)


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('godot')
    parser.add_argument('output')
    parser.add_argument('--runs',type=int,default=8)
    parser.add_argument('--timeout',type=float,default=75)
    parser.add_argument('--driver',nargs='+',default=['vulkan'],choices=['vulkan','d3d12'])
    raise SystemExit(0 if run(parser.parse_args()) else 1)
