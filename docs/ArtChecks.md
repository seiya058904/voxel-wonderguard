# 2.2.0 visual checks

[Art review in Chinese](ArtReview.md) · [Per-run measurements](benchmarks-2.2.json) · [Build instructions](../README.md)

## Windows performance

The baseline is [2.1.0](https://github.com/seiya058904/voxel-wonderguard/tree/650b4136efb667963cbf8725ad90306bba3265c2). The two builds ran from their own baked scenes with the Godot 4.8 stable console executable, Ryzen 7 9700X and Radeon RX 7900 XT. High preset, Forward+, 1920 × 1080, dummy audio, VSync off. Each process discarded 120 frames, then measured 300 or 360 frames. Three rounds alternated AB, BA and AB. Each pair matched towers, enemy populations, kills, frame count and simulation times. The table shows medians of three per-run results, with baseline on the left. The first row is wave 18. The rest inject a stress crowd at wave 35.

| Scenario | Towers | FPS | P95 ms | P99 ms |
|---|---:|---:|---:|---:|
| Mill campaign | 6 | 368.3 → 353.0 | 3.033 → 3.684 | 4.16 → 4.364 |
| Mill | 18 | 278.3 → 266.9 | 4.63 → 4.627 | 5.967 → 5.981 |
| Conch reef, 3× | 21 | 238.3 → 234.2 | 5.597 → 5.776 | 6.552 → 6.726 |
| Dense mill, 3× | 37 | 236.5 → 228.4 | 5.557 → 5.705 | 6.253 → 6.611 |
| Moon Dragon Court, 3× | 21 | 196.1 → 203.4 | 6.482 → 6.132 | 7.238 → 6.72 |
| Whale on the Sky Tide, 3× | 19 | 200.8 → 197.4 | 5.995 → 6.109 | 6.526 → 6.484 |
| Folded Starport, 3× | 22 | 218.8 → 217.7 | 6.191 → 5.901 | 7.666 → 6.464 |
| Storm Sails, 3× | 20 | 209.0 → 205.8 | 5.7 → 5.826 | 6.428 → 6.528 |

The largest P95 increase was on the mill campaign at 0.651 ms. The 37-tower stress case took 0.148 ms longer at P95. The dense mill used a median of 512.66 MiB of engine static memory and 431.19 MiB of reported video allocations, up from 500.51 and 426.73 MiB.

Across 7,560 frames per version, the baseline recorded no frames over 16.67 ms. Version 2.2 recorded 75, all in the final Storm Sails run. Chrome began loading the Web export at 07:38:40 UTC while that sample was still running. This run had a 20.977 ms P99 and a 23.055 ms maximum. The table and raw series include it. A separate three-pair Storm Sails test after Chrome closed gave P99 9.088 → 7.51 ms with 0 → 0 frames over 16.67 ms. Concurrent GPU workloads remain a risk.

In a separate test, all 16 maps cycled 12 times at 1280 × 720. Node count held at 179 at cycle boundaries. Static memory was 443.43 MiB on cycle one and 443.45 MiB on cycle twelve. These are engine counters. They do not measure process working set, cold boot, device temperatures or the experience on an integrated GPU.

## What was checked

- All 16 procedural boards were baked and compared to their scene versions. A footprint test found no occupied build sites. Four angles sampled at four times found no persistent visibility failures outside the gate allowance. Transient intersections remained at 6 of 125,760 road samples, 78 of 628,352 site samples and 0 of 1,536 panorama samples.
- Combat tests passed 232,881 checks. The same synthetic mid-wave records from 2.1 restored and matched outcomes in 48 map and difficulty combinations. No player files were used.
- The catalogue ran 516 demonstrations, with 2,363 shots, 183 impacts and 16 pulses. All completed. Each model was captured at six angles, six idle or movement times and six demonstration times per build. The new build also rendered six angles in desktop Compatibility for all 516 models. A passing geometry test or an unclipped image cannot determine artistic fidelity.
- The packaged Windows game ran on the mill, sky whale and storm fleet boards. Each guest test placed two defenders, started a wave, advanced at double speed, paused and exited without warnings or errors. The in-game guide passed the replay and exit check on Forward+ and Compatibility.
- The Web export uses the low preset, separate 112-pixel portraits, a subset UI font and on-demand audio. The recorded WebGL catalogue contains 403 programs. The PCM test passed all 36 cases. Chrome 159 ran the loopback export through all 48 slots, including upgrades, casting, a reload and resumption of the final slot. Browser checks used an isolated desktop profile. The first pass in this mixed menu and battle test recorded a 9.4 ms P99 requestAnimationFrame interval with a 181.2 ms maximum during first placement. The replay includes scene transitions and initial work. This is not an FPS measurement of sustained combat. Mobile devices and other browsers remain unverified for this build.

## Reproduce the measurements

Prepare separate 2.1 and 2.2 directories per the build instructions. Run the following with the 2.2 tools. Give the capture scripts a graphics backend and a fresh output directory. Pass the absolute script path to the other checkout for comparable views. A model plate uses its visible bounds to frame the subject. Map home views reflect the camera of each version. The side and reverse views share the same fixed cameras.

```powershell
python tools/paired_bench.py $base $next $out campaign mill reef dense garden tide starport storm --rounds 3 --godot $godot
& $godot --headless --path "$base/game" --script "$PWD/tools/compare_saves.gd" -- write $fixture 16
& $godot --headless --path "$next/game" --script "$PWD/tools/compare_saves.gd" -- check $fixture 16
& $godot --path game --audio-driver Dummy --disable-vsync --resolution 1920x1080 --script "$PWD/tools/island_study.gd" -- $maps all home,west,east,edge,reverse,later,hud 2
& $godot --path game --audio-driver Dummy --disable-vsync --resolution 640x360 --script "$PWD/tools/figure_study.gd" -- $plates both all all 2 all
& $godot --path game --audio-driver Dummy --disable-vsync --resolution 1600x900 --script "$PWD/tools/island_study.gd" -- $film 10 home,-9.43_1.84_-6.7_19_27_11.4 2 reel 30 4.5
```
