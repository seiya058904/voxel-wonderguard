"""Check a local Windows build through its own window.

Only a freshly launched process receives inputs. The game runs with a fresh
guest session and records its video and log in a new directory. The user's
cursor, display settings, normal saves and other windows are not involved.
"""
from pathlib import Path
import sys
import json
import subprocess
import time
import ctypes as ct
from ctypes import wintypes as win

ROOT = Path(__file__).resolve().parents[1]
USER = ct.windll.user32
CALLBACK = ct.WINFUNCTYPE(win.BOOL, win.HWND, win.LPARAM)
USER.GetWindowThreadProcessId.argtypes = [win.HWND, ct.POINTER(win.DWORD)]
USER.PostMessageW.argtypes = [win.HWND, win.UINT, win.WPARAM, win.LPARAM]
USER.EnumWindows.argtypes = [CALLBACK, win.LPARAM]
USER.GetClientRect.argtypes = [win.HWND, ct.POINTER(win.RECT)]

def find(pid):
    found = []
    @CALLBACK
    def capture(handle, param):
        value = win.DWORD()
        USER.GetWindowThreadProcessId(handle, ct.byref(value))
        if value.value == pid:
            r = win.RECT()
            USER.GetClientRect(handle, ct.byref(r))
            if r.right >= 780 and r.bottom >= 440:
                found.append((handle, r.right, r.bottom))
        return True
    USER.EnumWindows(capture, 0)
    return found[0] if found else None

class CaptureClock:
    """Read only RIFF chunk headers from the game's live MJPEG recording."""
    def __init__(self, movie, proc):
        self.movie = movie
        self.proc = proc
        self.position = self.frames = 0

    def read(self):
        if not self.movie.exists():
            return 0
        size = self.movie.stat().st_size
        with self.movie.open("rb", buffering=0) as reader:
            if not self.position:
                header = reader.read(4096)
                if b"movi" not in header:
                    return 0
                self.position = header.index(b"movi") + 4
            while self.position + 8 <= size:
                reader.seek(self.position)
                chunk = reader.read(8)
                length = int.from_bytes(chunk[4:], 'little')
                nxt = self.position + 8 + length + length % 2
                if len(chunk) < 8 or nxt > size:
                    break
                if chunk[:4] in (b'00db', b'00dc'):
                    self.frames += 1
                elif chunk[:4] != b'01wb':
                    raise RuntimeError(f"Unknown chunk {chunk!r} at {self.position}")
                self.position = nxt
        return self.frames

    def advance(self, count):
        stop = time.monotonic() + 48
        target = self.read() + count
        while self.read() < target:
            if self.proc.poll() is not None or time.monotonic() > stop:
                raise RuntimeError(f"Movie stopped at frame {self.frames} before {target}")
            time.sleep(.009)

def verify(build, tag, island=0):
    binary = ROOT / build / 'VoxelWonderguard.exe'
    assert binary.exists() and binary.with_suffix('.pck').exists()
    controls = ROOT / "evidence/v11/controls.json"
    if not controls.is_file():
        raise RuntimeError("Run res://qa/interaction_bench.gd at 1600x900 for current placement coordinates")
    routes = json.loads(controls.read_text(encoding="utf8"))["routes"]
    if not 0 <= island < len(routes):
        raise ValueError("Island not found in the current controls.json")
    first, second = routes[island][:2]
    output = ROOT / 'scratch' / tag
    output.mkdir(exist_ok=False)
    logfile = output / 'game.log'
    movie = output / 'capture.avi'
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = subprocess.SW_HIDE
    proc = subprocess.Popen([str(binary), '--windowed', '--resolution','1280x720',
           '--position', '2300,0', '--disable-vsync', '--log-file', str(logfile),
           '--write-movie', str(movie), '--fixed-fps','30',
           '--', '--guest'], cwd=binary.parent, startupinfo=startup, creationflags=subprocess.CREATE_NO_WINDOW)
    clock = CaptureClock(movie, proc)
    def send(event, key, info):
        current = win.DWORD()
        USER.GetWindowThreadProcessId(handle,ct.byref(current))
        if proc.poll() is not None or current.value != proc.pid:
            raise RuntimeError('Window closed')
        if not USER.PostMessageW(handle,event,key,info):
            raise RuntimeError('No event dispatch')
    def press(code, frames=13):
        sc=USER.MapVirtualKeyW(code,0)
        send(0x100,code,1+(sc<<16))
        clock.advance(2)
        send(0x101,code,0xc0000001+(sc<<16))
        clock.advance(frames)
    def click(x,y):
        xy=round(x*width/1600)+(round(y*height/900)<<16)
        send(0x200,0,xy)
        clock.advance(4)
        send(0x201,1,xy)
        clock.advance(2)
        send(0x202,0,xy)
        clock.advance(10)
    def mark(name):
        index = clock.read()
        print(name, index, flush=True)
        with (output / 'events.tsv').open('a', encoding='utf-8') as f:
            f.write(f'{index}\t{name}\n')
    handle = None
    try:
        clock.advance(35)
        window = find(proc.pid)
        if not window:
            raise RuntimeError("Live build did not create a game window")
        handle,width,height = window
        print('Windows x64 |', width, height, ' | PID',proc.pid,flush=True)
        mark('title')
        press(13,24)
        for _ in range(island):
            press(39,11)
        clock.advance(18)
        mark('map')
        press(13,28)
        mark('battle')
        press(ord(str(first["key"])))
        click(first["x"], first["y"])
        mark('first')
        press(ord(str(second["key"])))
        click(second["x"], second["y"])
        mark('second')
        press(32)
        press(88)
        clock.advance(135)
        mark('wave')
        press(80,23)
        mark('pause')
    finally:
        if proc.poll() is None:
            if not handle:
                window = find(proc.pid)
                handle = window[0] if window else None
            if handle:
                send(0x10,0,0)
        try:
            exit_code=proc.wait(timeout=50 if handle else 5)
        except subprocess.TimeoutExpired:
            # Only the QA process in the fresh guest folder can reach this path.
            proc.terminate()
            proc.wait(timeout=10)
            raise
    lines=logfile.read_text(encoding='utf-8',errors='replace').splitlines()
    warnings=[line for line in lines if 'ERROR' in line or 'WARNING' in line]
    print('Exit',exit_code,'| bytes',movie.stat().st_size,'| issues',len(warnings),'|',movie)
    for warning in warnings[:12]:print(warning)
    if exit_code!=0 or warnings or movie.stat().st_size<2500000:
        raise RuntimeError('Review build log and recording')

if __name__ == '__main__':
    verify(*sys.argv[1:3],int(sys.argv[3]) if len(sys.argv)>3 else 0)
