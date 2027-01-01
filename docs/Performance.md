# Historical benchmarks through 1.1.2

See [2.0 benchmarks and reproduction steps](Benchmarks.md) for current results. The older stress harness capped placement at 48. The legal placements on the original two test maps were 18 and 21. The labels in this archive have been corrected accordingly.

## Switching islands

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

## Measured results

Each cell lists **load / peak / P95 / P99** in milliseconds followed by **static / video memory change** in MiB. [Raw capture](switches.json) includes every interval, memory snapshots, compilation counters and separate probes.

### Cold selections

| Island | 1.0.0 | 1.1.0 |
| :-- | --: | --: |
| 晴日水车谷 | 145.32/145.32/17.06/17.14/+5.84/+0.55 | 63.82/42.72/16.92/18.69/+11.59/+4.27 |
| 云海红叶栈 | 78.60/78.60/17.21/17.32/-4.10/-0.55 | 21.10/21.10/16.97/17.22/+7.39/+3.72 |
| 极光冰港 | 104.17/104.17/17.14/17.26/-7.50/-1.83 | 92.18/25.17/19.66/23.41/+4.95/+2.45 |
| 书页王国 | 139.89/139.89/17.17/17.30/-9.02/-2.28 | 128.98/25.40/19.79/23.31/+3.93/+1.90 |
| 星钟天文台 | 96.47/96.47/17.23/17.41/-9.21/-2.92 | 108.83/34.13/17.05/28.15/+3.82/+1.25 |
| 糖霜小火车 | 145.20/145.20/16.98/17.16/-6.75/-2.34 | 130.19/37.83/17.12/24.93/+5.68/+1.82 |
| 锦鲤灯会 | 134.00/134.00/17.18/17.35/+0.70/-0.41 | 58.93/39.07/20.47/22.07/+11.09/+3.86 |
| 深海螺屋 | 117.89/117.89/16.93/17.09/-4.09/-1.46 | 80.20/35.41/16.99/30.54/+7.56/+2.71 |

Mean time to the first target frame fell from 120.19 to 85.53 ms (28.8% lower). The longest interval across all eight windows went from 145.32 to 42.72 ms. The mean time spent in the click handler changed from 100.15 to 0.25 ms.

### Hot selections

| Island | 1.0.0 | 1.1.0 |
| :-- | --: | --: |
| 晴日水车谷 | 95.00/95.00/17.12/17.21/+4.25/+0.55 | 17.61/17.61/17.03/17.29/+0.01/+0.00 |
| 云海红叶栈 | 69.42/69.42/17.12/17.53/-4.22/-0.55 | 17.40/17.40/16.90/17.18/+0.01/+0.00 |
| 极光冰港 | 69.97/69.97/17.01/17.23/-7.97/-1.83 | 22.78/22.78/19.64/20.20/+0.01/+0.00 |
| 书页王国 | 56.49/56.49/17.08/17.20/-9.89/-2.28 | 14.77/20.41/19.75/20.20/+0.01/+0.00 |
| 星钟天文台 | 41.26/41.26/17.23/17.34/-9.95/-2.92 | 17.60/17.60/17.05/17.17/+0.01/+0.00 |
| 糖霜小火车 | 60.07/60.07/17.16/17.37/-7.65/-2.34 | 17.60/17.60/16.94/17.18/+0.01/+0.00 |
| 锦鲤灯会 | 98.80/98.80/17.15/17.49/+0.33/-0.41 | 22.88/22.88/19.74/20.03/+0.01/+0.00 |
| 深海螺屋 | 63.62/63.62/16.96/17.32/-4.65/-1.46 | 17.87/17.87/17.19/17.62/+0.01/+0.00 |

Mean time to the first target frame fell from 69.33 to 18.56 ms (73.2% lower). The longest interval across all eight windows went from 98.80 to 22.88 ms. The mean time spent in the click handler changed from 54.15 to 2.92 ms.

### What changed

The old click handler built the whole terrain, route and animated scenery synchronously. A separate synchronous probe of the retained source recipe and baked equivalent (`res://qa/stage_bench.gd`) averaged 107.67 ms for procedural construction, 7.12 ms for loading and 0.54 ms for mounting. The probe reuses a process and already loaded dependencies. It excludes the queue, draw and presentation, so its times do not add up to the first-frame result.

The new desktop path can keep drawing while a scene loads. It retains two prior islands and one prepared scene, with at most one resource request in flight. Reusing a scene also avoids new pipeline compilations on the measured revisits. In a separate 96-selection test with extra rapid clicks, the end-of-pass node count remained at 175 from pass 2 through 12. Static allocations were 178.72 MiB on pass 2 and 178.68 MiB on pass 12. This is a short eviction test.

**Trade-offs.** Cold mean P99 increased from 17.25 to 23.54 ms. The observatory took 12.36 ms longer to appear, even as its worst frame fell from 96.47 to 34.13 ms. Mean cold memory change was +7.00 MiB of static allocations and +2.75 MiB of video memory in 1.1.0. Repeated selections added less than 0.01 MiB on average. An experimental all-shader warmup increased mean cold P99 to 36.36 ms, so the shipped build restricts explicit warmup to combat effects during the title screen. A separate experimental run with concurrent browser and video work saw a 327.98 ms frame. It is excluded from the paired runs above.

The one-to-two-second desktop stall was not reproduced in this configuration. Pipeline counters and viewport GPU timings cannot isolate driver compilation or uploads. On another GPU or with empty driver caches the result may differ. The WebGL path uses single-threaded scene mounting and may pause on first shader use. The desktop numbers do not apply to it.

### Browser startup and first visits

A first pass on Chrome with ANGLE and a Radeon RX 7900 XT exposed a series of blocking WebGL link queries. One selection of the pop-up book produced an 8.63 s animation callback gap even without screenshots. After parallel submission, a repeat on the same machine with the locally staged site showed 263 ms at this selection. The first run used the public build before this change. The two measurements omit screenshots and measure the largest gap in browser animation callbacks around this input. Neither is a hardware guarantee.

For the Web build, `tools/web_programs.py` runs a real export in a clean, local Chrome profile. It records the GLSL submitted by Godot during the opening, all eight island visits and initial combat. This build-only pass skips draw calls on the software GPU. It records sources, with visual testing performed separately on the unmodified browser game. Only the compressed deduplicated source catalogue is staged for Pages. Build profiles, progress and logs stay under the ignored scratch directory. Re-run the collector after staging a new export. The catalogue is tied to the engine version and the game's shaders.

When [parallel linking](https://developer.mozilla.org/en-US/docs/Web/API/KHR_parallel_shader_compile) is supported the browser submits the catalogue once, on the game's own WebGL 2 context. Each entry can be used once and only for identical vertex and fragment sources. Unmatched entries remain bounded by the 350-program limit. The engine checks the real link result and sets its own uniforms. If the optional catalogue cannot load, the extension is unavailable or sources differ, the ordinary Godot path still works. The cost is additional GPU resources at startup. A different driver can still pause on compilation or first draw.

## 1.1.2 update

Paired measurements on Godot 4.8 stable (Windows 10, Ryzen 7 9700X, Radeon RX 7900 XT) compare `ad34207` (1.1.1) against 1.1.2 under identical harnesses. Desktop and browser numbers use different clocks and capture paths and are reported separately.

- **Desktop Forward+ (`frame_bench.gd`, 1920 × 1080, High / Q2, VSync off, 300 frames)** · Normal combat (map 0, wave 18): 339.6 → 378.8 FPS (+11.5%), peak frame 63.54 → 4.77 ms (-92.5%, 1 → 0 frames over 16.67 ms). Synthetic wave-35 stress (map 0 / map 7): 254.1 → 300.4 FPS (+18.2%) and 252.4 → 277.9 FPS (+10.1%), simulation work mean 1.462 → 1.176 ms (-19.6%) and 1.464 → 1.230 ms (-16.0%), mid-combat pipeline compilations 1 → 0 on both maps, peak frame on map 0 24.83 → 5.88 ms (-76.3%).
- **Desktop navigation & stability (`interaction_bench.gd`, `cache_test.gd`, `switch_bench.gd`)** · Guide open fell from 97.43 to 29.10 ms (-70.1%) and guide demo open from 38.27 to 26.31 ms (-31.3%). Replacing the single in-flight island request slot with a concurrent dictionary removed an intermittent rapid-click eviction race in `cache_test.gd` (3/3 consecutive passes, 175 nodes steady). Eight-island `switch_bench.gd` stayed consistent (cold mean 35.46 ms, hot mean 17.57 ms).
- **WebGL 2 Compatibility (local Chrome ANGLE D3D11, 1280 × 720, clean profile)** · Skipping redundant `gl.compileShader` / `COMPILE_STATUS` queries for pre-submitted catalogue sources eliminated 7,407 ms of synchronous shader-status stalls (7,407 → 0 ms). Extending the build-time recorder wait windows raised catalogue coverage from 307/317 (10 misses) to 317/317 (0 misses, 326 recorded programs). Worst `requestAnimationFrame` gap across guide, demo, all eight islands, first battle and meteor cast fell from 706.3 to 81.2 ms (-88.5%), with stalls ≥ 100 ms reduced from 7 to 0 and JS heap from 162.63 to 151.09 MiB. Full `browser_check.py` matrix (24 map/difficulty starts + guide + IDBFS reload) and 20-wave + endless campaign passed with 0 issues.
