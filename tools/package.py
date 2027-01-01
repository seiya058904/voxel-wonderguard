"""Assemble a self-contained Windows zip from a Godot release export."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import argparse
import hashlib
import re

root = Path(__file__).resolve().parents[1]
game = root / "game"
version = re.search(r'config/version="([\d.]+)"', (game / "project.godot").read_text(encoding="utf8"))[1]
name = f"VoxelWonderguard-{version}"
out = root / "delivery" / name
out.mkdir(parents=True, exist_ok=True)
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--windows", type=Path, default=root / "build/windows", help="Windows export directory")
windows = parser.parse_args().windows
files = [windows / f"VoxelWonderguard.{ext}" for ext in ("exe", "pck")]
files.extend([root / "docs/Play.md", root / "docs/Credits.md", root / "LICENSE"])
files.extend(sorted((root / "licenses").glob("*.txt")))
assert len(files) == 8 and all(p.is_file() and p.stat().st_size > 0 for p in files)
with files[0].open("rb") as binary:
    assert binary.read(2) == b"MZ"
assert files[1].stat().st_size > 55_000_000
archive = out / f"{name}-Windows-x64.zip"
with ZipFile(archive, "w", ZIP_DEFLATED, compresslevel=7) as z:
    for path in files:
        subdir = "licenses/" if path.parent.name == "licenses" else ""
        z.write(path, name + "/" + subdir + path.name)
with ZipFile(archive) as z:
    assert len(z.namelist()) == 8 and z.testzip() is None
print(hashlib.sha256(archive.read_bytes()).hexdigest(), archive.name, archive.stat().st_size)
