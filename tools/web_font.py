"""Build the variable Web UI font from the actual localized game copy."""
from pathlib import Path
import sys
from fontTools import subset
from fontTools.ttLib import TTFont

root = Path(__file__).resolve().parents[1] / "game"
source = root / "fonts/NotoSansSC.ttf"
target = root / "baked/WonderguardUI.ttf"
font = TTFont(source, recalcTimestamp=False)
original = font.getBestCmap()
# Cover formatted numbers, keyboard hints and punctuation even when a string
# is assembled at runtime. Player-facing text is stored in scripts and scenes.
characters = set(range(32,127)) | {0xa0, 0x3000}
for file in sorted(root.rglob("*")):
    if file.suffix not in (".gd", ".tscn", ".godot", ".tres"):
        continue
    if file.relative_to(root).parts[0] in (".godot", "qa", "baked") or file.stem.endswith("_test"):
        continue
    characters.update(ord(c) for c in file.read_text(encoding="utf8") if c.isprintable())
missing = characters - original.keys()
if missing:
    sys.exit("The source font is missing " + " ".join(f"U+{x:04X} {chr(x)}" for x in sorted(missing)))
settings = subset.Options()
settings.name_IDs = ["*"]
settings.name_languages = ["*"]
settings.recalc_timestamp = False
worker = subset.Subsetter(options=settings)
worker.populate(unicodes=characters)
worker.subset(font)
# Retain the copyright, license records, localized weight names and axes.
names = {1:"Wonderguard UI", 3:"Wonderguard UI 2.0", 4:"Wonderguard UI Regular",
         6:"WonderguardUI-Regular", 16:"Wonderguard UI", 25:"WonderguardUI"}
for entry in font["name"].names:
    if entry.nameID in names:
        entry.string = names[entry.nameID].encode(entry.getEncoding())
target.parent.mkdir(exist_ok=True)
font.save(target)
with TTFont(target) as result:
    assert not characters.difference(result.getBestCmap())
    assert any(a.axisTag == "wght" and a.minValue <= 510 and a.maxValue >= 900
               for a in result["fvar"].axes)
    assert result["name"].getDebugName(0)
    assert result["name"].getDebugName(13)
    print(f"Web font covers {len(characters)} code points including UI weights 510/680/900"
          f" in {target.stat().st_size:,} bytes")
