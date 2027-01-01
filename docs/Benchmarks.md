# 2.0.0 measurements and acceptance

[Raw samples](benchmarks-2.0.json) · [Previous releases](Performance.md) · [Game controls](Play.md)

## Replaying the Windows comparison

The paired baseline is [1.1.2 at 8309bd6](https://github.com/seiya058904/voxel-wonderguard/tree/8309bd6406a04d81672901c7c0eb0299e94ef2c9). Both trees use the 2.0 [frame test](../game/qa/frame_bench.gd) and their own baked islands. Run Godot 4.8 stable on Windows 10.0.22631 with the editor executable, Forward+ at 1920 × 1080, High quality, dummy audio, VSync off and no frame cap. Local hardware was a Ryzen 7 9700X with a Radeon RX 7900 XT. These numbers describe that machine and test build.

Each case ran three times in fresh processes. The old tree ran first in rounds 1 and 3, the new tree first in round 2. Each run discarded 120 warmup frames. The table reports the median of three per-run results. P95 measures wall time between rendered frames. The JSON also includes CPU-side frame work, renderer GPU time and pipeline compilations. GPU memory is the engine’s reported allocation.

| Case | Towers | Peak enemies | Kills | Frames/s | P95 ms | Million triangles/frame | GPU MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Mill | 18 | 258 | 102 | 302.2 → 301.9 | 4.12 → 4.12 | 2.960 → 2.131 | 435.7 → 405.9 |
| Reef 3× | 21 | 230 | 259 | 246.4 → 243.9 | 5.29 → 5.41 | 2.450 → 1.856 | 440.1 → 410.6 |
| Campaign | 6 | 55 | 15 | 372.3 → 374.5 | 3.05 → 3.02 | 1.433 → 1.216 | 406.4 → 372.6 |
| Garden 3× | 21 | 231 | 154 | 194.4 | 6.76 | 1.504 | 407.7 |
| Dense 3× | 37 | 201 | 278 | 242.8 → 242.0 | 5.34 → 5.36 | 2.824 → 2.477 | 455.0 → 425.2 |

The four paired cases submit 12.3–28.0% fewer triangles and allocate 29.5–33.8 MiB less GPU memory. Throughput stayed close to the baseline. P95 improved by 0.032 ms on Campaign and 0.007 ms on Mill. It rose by 0.119 ms on Reef and 0.025 ms on Dense. No sampled frame in these 27 runs exceeded 16.67 ms. Garden varied from 154.0 to 209.4 fps across the three runs. Treat small differences as variation at this sample size.

Campaign uses earned gold on wave 18. Stress cases start wave 35 with an enlarged treasury and 262 additional enemies including six bosses, then advance through warmup and sampling. Mill and Reef use the legacy placement lattice. Dense scans every legal cell. Actual placements are constrained by terrain and tower spacing. The test checks identical tower counts, sample frames, kills, start and end simulation clocks and enemy population statistics for each pair. Garden uses the expanded roster and has no 1.1.2 counterpart. Times at 3× include all fixed simulation ticks.

To repeat the comparison, prepare two independent builds as described in the [README](../README.md). Copy the 2.0 frame test to the same path in the baseline and create an evidence directory in each tree. Repeat from each root, changing the output label for each run. Run the final command in 2.0 only.

```powershell
$flags = @("--path","game","--audio-driver","Dummy","--resolution","1920x1080","--disable-vsync","--script","res://qa/frame_bench.gd","--")
godot @flags rcMax0 0 35 0 2 360 stress metrics
godot @flags rcFast0 7 35 0 2 300 stress triple metrics
godot @flags rcNorm0 0 18 17 2 360 metrics
godot @flags rcDense0 0 35 0 2 300 stress dense triple metrics
godot @flags rcNew0 11 35 0 2 300 stress frontier triple metrics
```

## Switching and residency

At 1600 × 900 and a 60 fps cap, the mean time from selecting one of the original eight islands to seeing it mounted changed from 41.57 to 38.85 ms. Revisits changed from 17.35 to 17.42 ms. Across all 12 islands the 2.0 means were 34.11 and 17.43 ms. This measures a first selection in a fresh process with existing driver caches. The first page load and cold shader compilation are separate costs. One run per island is sensitive to other system activity.

The desktop cache keeps two prior boards, the browser one. During a 12-pass desktop map cycle the node count held at 158 and the last pass reported about 218 MiB in GPU allocations. In the guide, leaving a page cancels obsolete queued previews. Closing trims the idle cache to eight meshes. A test deliberately holding all 516 preview meshes at once used about 409 MiB of additional static memory.

```powershell
godot --path game --resolution 1600x900 --disable-vsync --audio-driver Dummy --script res://qa/switch_bench.gd -- v2check 0
godot --path game --resolution 1600x900 --disable-vsync --audio-driver Dummy --script res://qa/interaction_bench.gd
godot --path game --disable-vsync --audio-driver Dummy --script res://qa/cache_test.gd
```

Repeat the first command with IDs 0–11. The second creates the route probes needed by the browser input checks.

## Browser download and rendering

The gzip-compressed game data fell from 38,408,019 to 21,366,900 bytes (44.4%). The seven staged files listed in the JSON total 49,063,310 and 32,025,317 bytes respectively (34.7% smaller). These are file sizes before HTTP transfer encoding. They exclude audio worklets, tracks fetched during play and HTTP overhead. The engine remains 9,519,862 bytes. The Web build uses a 573,872-byte variable font covering 1,248 code points, smaller WebP portraits and 23 on-demand music and ambience streams. The Windows edition retains the original font and portraits.

Web starts on Low on every page load, with contact shadows and no MSAA. It caps the backing canvas at 1280 × 720 on coarse pointers and 1600 × 900 on other devices. Low reduces the 3D render scale while keeping interface coordinates separate. The same layouts, slots, upgrade choices, wave plans and combat code run in both editions. The [program recorder](../tools/web_programs.py) visited all 12 boards and recorded 252 shader pairs in the local Chrome build. Drivers compile their own programs. Different source or unavailable parallel compilation falls back to normal browser linking.

Cold start is still a regression. On local HTTP with a clean Chrome 159 profile, the 1.1.2 smoke script logged the title at 10.3 s. An early full-motion 2.0 build took 27.6 s. Sharing secondary joints on the Compatibility renderer reduced this to 18.5 s in a repeat smoke run. The campaign test logged 17.8 s. That 3× run finished wave 20 with 25 lives and 1,114 kills, then entered wave 21. The longest observed callback interval was 225 ms. Each title timestamp includes browser launch and a 1.2 s wait after the game signaled ready. These single observations exclude Internet download time and vary under load. Staging only the first 97 shader pairs brought the title up sooner but delayed the first saved battle to 54.8 s, so the release stages the entire catalogue.

Chrome tested the 12 × 3 map and difficulty matrix and restored a live wave from IndexedDB. The touch runs exercised the last partial shelf of the guide, attack preview, camera controls, roster change, build, upgrade, sale, meteor, portrait interruption, quality change and restore. Each checked 11 save states. Medium can pause for shader compilation. The time below includes the tap and two frame callbacks.

| Emulated screen | CSS pixels | Backing pixels | First ready (s) | Low to Medium (s) |
| --- | ---: | ---: | ---: | ---: |
| Phone | 667 × 375 | 1280 × 720 | 18.20 | 3.44 |
| Phone with insets | 844 × 390 | 1280 × 620 | 18.47 | 9.84 |
| Tablet | 1024 × 768 | 986 × 720 | 17.36 | 3.45 |

The Firefox 159 smoke test placed and upgraded a defender and resumed the active wave from IndexedDB. It **failed the strict warning check**. It logged the title at 42.0 s, a 4.69 s frame gap, a WebAssembly exception-handling deprecation warning and audio worklet timeouts on reload. Treat audio and startup on Firefox as open issues. Edge and WebKit were unavailable locally. The functional sweeps ran on release candidates. Final Compatibility corrections anchored temple bells to the eaves, restored the horizontal axis of the gramophone platter and synchronized the orb and its ring. The native Compatibility renderer then passed the framing and ordnance sweeps.

```powershell
python tools/browser_check.py http://127.0.0.1:8124/ matrix
python tools/browser_check.py http://127.0.0.1:8124/ campaign --campaign
python tools/touch_check.py local cutout --screen cutout
python tools/touch_check.py local compact --screen compact
python tools/touch_check.py local tablet --screen tablet
```

These optional tests use Python Playwright and installed browsers. They run scripted input in isolated profiles and inspect their own IndexedDB records. Browser frame callbacks measure scheduling and include stalls. The emulated displays use the desktop GPU. Android Chrome and iOS Safari on physical phones remain unverified.

## Saves, visuals and late waves

The packaged Windows executable and data file were matched against the ZIP, then launched locally in guest mode. The check built two defenders, started wave 1, changed speed, paused and closed the game. The longer runs below used the project and scripts.

- The headless suite exercised 175,285 combat assertions, 155 archive checks and 79 touch checks. The compatibility fixture carried 24 earlier slots across 49 files. The test reopened both copies, advanced each for ten steps and compared snapshots and events.
- A separate 36-slot stress run held 4,223 enemies across peak snapshots, with two generations totaling 6,856,386 bytes. It verified 396 resumes. P95 across 432 checkpoint writes was 16.13 ms, with 14 over 16.67 ms. P95 across 11 full archive opens was 642.77 ms. Windows performs its initial archive read on a worker. These are lab measurements without power-loss or physical storage failure testing.
- An overloaded run exposed a missed settings write while two processes competed for the same slot. An overdue writer gets one final immediate check for a free token. Closing retries a busy settings save and preserves campaign conflicts. Three concurrent retests exercised 16 contested slots each with zero failures.
- The mesh audit found 460 distinct defender forms and 56 enemies. The guide battle test completed all 516 sequences. An automated camera pass checked 5,160 rendered frames and another 3,440 artillery samples for clipping. The test does not measure likeness to concept art. A separate visibility sweep checked 556,512 road, tower and panorama samples. There were 104 transient overlaps and no persistent occlusions outside the gate allowance.
- Scripted play on Moonlit Porcelain Garden and Cloud Whale Post cleared wave 20, saved and resumed in wave 21. The two lineups together used the eight late additions. The scripts used the real interface with a fixed frame step. This is separate from the timed frame test and from human balance testing.
- Across 216 scripted matches (18 plans on each island), the tactical plan cleared all 12 islands on every difficulty with full lives. Mixed cleared 3/12 on normal. Guided cleared 12/12 on normal and 0/12 on challenge. The two-tower plan cleared 0/12 on easy. These are outcomes for specific placements and decisions. They do not estimate player win rates.

```powershell
godot --headless --path game --script res://qa/review_archive.gd -- slots
godot --headless --path game --script res://sim/balance_test.gd -- --map=11 --all
godot --path game --audio-driver Dummy --disable-vsync --script res://units/showcase_test.gd -- framing
godot --path game --audio-driver Dummy --disable-vsync --script res://units/showcase_test.gd -- ordnance
godot --path game --audio-driver Dummy --resolution 1600x900 --disable-vsync --fixed-fps 8 --script res://qa/review_player.gd -- 11 fleet brief lineup=FFEEEE gallery
godot --path game --audio-driver Dummy --resolution 1280x720 --disable-vsync --fixed-fps 8 --script res://qa/review_player.gd -- 10 post brief lineup=EEEEEE
```

Rendering decisions drew on [Godot’s MultiMesh guidance](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html), the [Web export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) and [MDN WebGL best practices](https://developer.mozilla.org/en-US/docs/Web/API/WebGL_best_practices). The build-only font step follows the [FontTools subset API](https://fonttools.readthedocs.io/en/latest/subset/index.html).
