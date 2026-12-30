# Switching islands

The desktop comparison uses Godot 4.7.2 stable on Windows with a Ryzen 7 9700X and Radeon RX 7900 XT. Both runs use Forward+ at 1600 × 900, high quality, a 60 fps cap, VSync disabled and Dummy audio. These measurements are for the editor executable running the game, with a non-persistent test profile.

## Capture protocol

Run the same `game/qa/switch_bench.gd` against 1.0.0 and 1.1.0. The original local revision is `4e0391f6b52308ad0fbda814cae5a360982337cb`. Its private design archive is outside this repository. The 1.1.0 run requires the eight baked scenes described in the [build instructions](../README.md).

```powershell
New-Item -ItemType Directory -Force evidence/v11
foreach ($map in 0..7) {
    godot --path game --resolution 1600x900 --disable-vsync --audio-driver Dummy --script res://qa/switch_bench.gd -- current $map
}
godot --path game --audio-driver Dummy --script res://qa/cache_test.gd
godot --path game --resolution 1600x900 --disable-vsync --audio-driver Dummy --script res://qa/interaction_bench.gd -- 0 timing
```

Each target starts in its own process. The harness settles on map 0 for 60 frames, or map 1 when testing map 0. Cold means the first selection of that target. OS and driver caches are left intact. Hot means selecting it again after returning to the starting island for 60 frames. One pair per map per build. The title and hover shortcuts are skipped to force an unprepared target.

Time starts after a completed frame with a map selection through the game's click handler. Load ends at the first post-draw event with the target island and layout bound. It excludes monitor scanout and the remaining camera motion. The 120 intervals include the click and the transition. P95, P99 and peak are ordered samples 114, 119 and 120. An isolated long frame can escape both percentiles. Memory is the change after 120 frames in Godot static allocations and reported video memory, in MiB. These counters exclude some driver and process allocations. A negative change means the previous scene used more memory.

## Browser replay

With Python Playwright and Chrome available, first generate the screen coordinates using the interaction run above. Start the staged site as described in the README. Then run the following commands from the repository root.

```powershell
python tools/browser_check.py http://127.0.0.1:8124/ matrix
python tools/browser_check.py http://127.0.0.1:8124/ campaign --campaign
```

The first pass visits the guide and starts a battle in every map and difficulty. It builds, upgrades, casts, checks the saved state in IndexedDB and reloads the final battle. The campaign uses the normal economy on the first island at easy difficulty and continues past wave 20. Both use new browser contexts and real keyboard and pointer events. Browser animation callback intervals include scheduling and capture overhead. They cannot be compared directly with Godot post-draw intervals.
