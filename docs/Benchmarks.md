# 2.1.0 measurements and acceptance

[Per-run data](benchmarks-2.1.json) · [Defender review](Sculpts.md) · [Controls and migration](Play.md)

## Windows

The baseline is [2.0.0](https://github.com/seiya058904/voxel-wonderguard/tree/2c45df50c6bad95fdc5001cf1d2552b244378aea). Tests used a Ryzen 7 9700X and Radeon RX 7900 XT on Windows with the Godot 4.8 stable console executable. Both projects used their own baked boards. The renderer was Forward+ at 1920 × 1080 on High, uncapped, with VSync off and dummy audio. Each process discarded 120 warmup frames and captured 300 or 360 active frames. A script checks tower counts, enemy populations, kills, simulation times and frame counts for each pair. These figures describe the scene running in the editor executable. We tested the exported Windows game separately.

Values below are medians of per-run percentiles in milliseconds. Each column goes from 2.0 to 2.1. The three rounds used AB, BA, AB ordering. A background art check ended during the first campaign pair. The other pairs ran without concurrent rendering tests.

| Load | Towers | P95 ms | P99 ms |
| --- | ---: | ---: | ---: |
| Mill campaign, wave 18 | 6 | 3.507 → 3.417 | 4.631 → 4.492 |
| Mill stress, wave 35 | 18 | 5.205 → 4.959 | 6.146 → 6.126 |
| Conch reef stress, 3× | 21 | 6.130 → 5.670 | 7.265 → 6.638 |
| Dense mill stress, 3× | 37 | 6.244 → 6.047 | 7.263 → 6.871 |
| Garden stress, 3×, initial | 21 | 6.284 → 7.420 | 6.936 → 8.671 |
| Garden stress, 3×, follow-up | 21 | 6.197 → 6.456 | 7.091 → 7.314 |

The garden gained a moving dragon, an inset landscape and waterfalls. Reusing the cloud field for the star band removed a second noise pass. A further four alternating pairs still showed a 4.2% P95 regression. The scenery is heavier, at 1.60 vs 1.50 million triangles per frame across all passes. The wave 35 stress cases use an injected crowd and extra gold. Results do not estimate normal enemy arrival rates.

None of the sampled steady battle frames in either set exceeded 16.67 ms. Loading, entering a map and building the first tower fall outside those samples. Fresh process to first title draw increased from 4.40 s to 4.85 s with system and driver caches left intact. Peak engine-reported static memory in the main series rose from 397.68 to 404.78 MiB. Dense mill median reported GPU allocation was 427.25 → 426.73 MiB. A separate rapid-navigation test cycled all 16 boards 12 times with a two-board cache. Node count held at 154 at cycle boundaries. Static memory read 328.81 MiB after the first cycle and 328.87 MiB after the last. These are engine counters, not a process working set or a long-term leak guarantee.

## Effects and animation

[Effects test](../tools/effects_bench.gd) isolates CPU dispatch and updates. Each frame advances 50 ms of effect time and emits 33 lightning segments or 33 spark clusters. Eight fresh processes in ABBA ABBA order ran three repetitions per configuration. Each repetition has 13 warmup and 200 sampled frames. High lightning P95/P99 fell from 0.760/0.787 to 0.154/0.177 ms. Low fell from 0.221/0.231 to 0.088/0.116 ms. A connected ribbon now carries the forks. High spark P50 rose from 0.344 to 0.359 ms, while P95 fell from 0.432 to 0.385 ms. These figures cover the particle code alone.

Three sample instants were rendered for each of 460 defender forms and 56 enemies. Visual checks used contact sheets and selected close-ups. They do not exhaust all possible joint positions. Hit, shield and damage-over-time feedback consume combat events. Some attacks resolve instantly and their visual trails outlive the damage. Short effects can fall between rendered frames at 3×.

## Web

Fresh headless Chrome 159.0.8154.113 and Firefox 159.0 processes used a 1280 × 720 viewport, a loopback HTTP server and empty profiles. The clock runs from navigation to the first animation callback that sees the title ready. All three pairs per browser alternated AB, BA, AB. This includes decompression, linking and engine initialization. It excludes Internet latency. The last visual correction to Folded Starport's distant bridge and a caption came after these timings. Neither is mounted at startup.

| Browser | Title s | Worst animation gap s | Loading rAF P95 / P99 ms | Gaps over 250 ms |
| --- | ---: | ---: | ---: | ---: |
| Chrome | 17.277 → 14.432 | 10.408 → 1.666 | 10,408 / 10,408 → 12.9 / 26.7 | 3 → 4 |
| Firefox | 37.749 → 31.978 | 33.812 → 1.384 | 30 / 33,812 → 829 / 1,241 | 2 → 32 |

The shader catalogue now stages work on the actual canvas at the same time as the game downloads. Low-memory, coarse-pointer and non-parallel paths prepare only the opening set. Enemies and defenders have separate shader variants. The title arrives earlier and long single freezes have shortened, but Firefox still spends many frames linking programs. Loading callback percentiles are sensitive to the number of callbacks a blocked browser can deliver. They must not be read as in-battle frame times. Firefox logged a WebAssembly deprecation and a microtask ordering warning on both versions. The measurements do not establish that an audio device will never time out.

The low preset remains the Web default. The Chrome replay built and upgraded a tower, cast a meteor and checked the active save in all 48 slots. It resumed the last slot after a reload. A separate Chrome campaign reached wave 21 with six evolved defenders. Touch tests used emulated 667 × 375, 844 × 390 and 1024 × 768 screens. These tests used the release game data. The loading comparison predates the removal of a redundant cover preload and the following audio change.

Firefox resumed an active wave from IndexedDB and produced non-silent audio, but its strict console check failed on browser warnings. A screen switch took 7.50 s on one run. A repeat logged four audio worklet timeouts at reload. Closing the old audio connection at page exit alone did not prevent a repeat. The Web build now limits PCM refills to one outstanding request per worklet and groups up to four ordinary audio blocks per request. This bounds the backlog when the main thread stalls. Long stalls can still drain the buffer and interrupt sound.

Run `node tools/audio_test.js` after staging the site. This replays the exported processor in 36 combinations of channel count, buffer capacity and reply delays. With a 16-block buffer and prompt replies, 400 blocks require 100 messages instead of 400. The test checks channel order, wraparound, silent gaps and recovery. A Chrome smoke test with the new driver verified non-silent output before and after a reload. Playback timing at a physical speaker and sustained thermal behavior on a phone remain untested.

## Reproduction

Use separate directories with imported games, baked maps and fully staged sites as described in the [build instructions](../README.md). Run the current test tools against both trees. Use an unused fixture path for the save test. The browser comparison needs Python Playwright with Chrome and Firefox installed. The Firefox executable can also be supplied with `--firefox PATH`.

```powershell
python tools/paired_bench.py $old $new $nativeOutput title campaign mill reef dense garden --rounds 3 --godot $godot
python tools/paired_bench.py $old $new $moonOutput garden --rounds 4 --godot $godot
python tools/paired_bench.py $old $new $webOutput chrome firefox --rounds 3
$check = (Resolve-Path tools/compare_saves.gd).Path
& $godot --headless --path "$old/game" --script $check -- write $fixture
& $godot --headless --path "$new/game" --script $check -- check $fixture
```

The old project produced 36 synthetic wave-five saves, one per map and difficulty. The new project restored them, checked board geometry and tower sites, and matched the old wave outcomes. An independent campaign bot cleared all 16 routes on Challenge. JSON restore and replay on Standard reached wave 20 on every route. The last island also passed a 466-check walkthrough using the GUI. Bot runs do not establish balance for human players.

The Windows visibility check sampled the bottom bar, right bar, panorama and map-selection camera at four phases. Of 125,760 lane samples and 628,352 tower samples, 3 and 85 were temporarily covered respectively. All 1,536 panorama samples were clear. No sample stayed covered at all four phases. The check excludes the 1.1 m entry and exit allowances. Free camera motion and overlapping enemies are outside this test. The final extra scenery on Folded Starport was checked separately.

The eight selected concepts became eight playable boards. Four reuse the exact original routes for compatibility, including the mineral furnace door and the lotus in the centre of the garden. These are 3D interpretations. Road curves, placement gaps, character proportions and small ornaments differ from the paintings.

---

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
