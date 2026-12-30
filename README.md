<p align="center"><img src="game/ui/emblem.svg" width="80" alt="Voxel Wonderguard"></p>

<h1 align="center">Voxel Wonderguard · 体素奇境塔防</h1>
<p align="center">Eight tiny worlds. Twenty waves. One more night at the lighthouse.</p>

<p align="center">
  <a href="https://seiya058904.github.io/voxel-wonderguard/"><strong>Play in your browser</strong></a>　·　
  <a href="https://github.com/seiya058904/voxel-wonderguard/releases/download/v1.1.0/VoxelWonderguard-1.1.0-Windows-x64.zip"><strong>Download for Windows</strong></a>　·　
  <a href="https://github.com/seiya058904/voxel-wonderguard/releases/download/v1.1.0/VoxelWonderguard-1.1.0-Gameplay.mp4"><strong>Gameplay film ↗</strong></a>
</p>

[![The islands of Voxel Wonderguard, captured in Godot](docs/media/cover.jpg)](https://seiya058904.github.io/voxel-wonderguard/)

[![Build and publish](https://github.com/seiya058904/voxel-wonderguard/actions/workflows/publish.yml/badge.svg)](https://github.com/seiya058904/voxel-wonderguard/actions/workflows/publish.yml)
[![Release](https://img.shields.io/github/v/release/seiya058904/voxel-wonderguard?color=127973)](https://github.com/seiya058904/voxel-wonderguard/releases/latest)
  **Single player**　·　**简体中文**　·　[游玩指南](docs/Play.md)

Watch the waterwheel turn while you find a bend that covers two lanes. Place a cannon, freeze the crowd, then choose how your defenders evolve. Every fifth wave brings a boss. Clear wave 20 to keep the same defenses and take on endless mode.

## An island at a time

| [Sunlit mill](docs/media/mill.jpg) | [Pop-up kingdom](docs/media/book.jpg) | [Clockwork observatory](docs/media/stars.jpg) |
| :--: | :--: | :--: |
| ![Mill](docs/media/mill.jpg) | ![Book](docs/media/book.jpg) | ![Stars](docs/media/stars.jpg) |
| **Frosting express** | **Koi lanterns** | **Conch reef** |
| ![Train](docs/media/candy.jpg) | ![Koi](docs/media/kites.jpg) | ![Reef](docs/media/reef.jpg) |

Build a six-unit roster from **48 defenders** and inspect **56 enemies** in the animated field guide. Each defender has two final evolutions. Each island has three difficulties and a separate save for each. The [title screen](docs/media/title.jpg) and [1080p film](https://github.com/seiya058904/voxel-wonderguard/releases/download/v1.1.0/VoxelWonderguard-1.1.0-Gameplay.mp4) use real game renders. The film follows a scripted battle and camera path.

## First watch

| Action | Controls |
| --- | --- |
| Pick a defender, place, repeat | **1–6**, left click, hold **Shift** for more |
| Edit roster, upgrade, sell | **Tab**, **U**, **Delete** |
| Start a wave, change speed, pause menu | **Space**, **X**, **P** |
| Aim a meteor | **F**, then left click |
| Zoom, rotate, pan, reset | Wheel, right drag, middle drag, **R** |
| Hide the interface | **H** |

**Browser** · Use a desktop browser with WebGL 2 and hardware acceleration. Allow time for the first scene to compile. Click to enable sound. The engine and game data are compressed for download. Long music loops download on demand. Your progress stays in this browser's site data. Use one tab, return to the menu before closing, and avoid clearing site data.

**Windows x64** · Extract the whole archive, then run `VoxelWonderguard.exe` beside `VoxelWonderguard.pck`. This unsigned build works offline with Forward+ lighting and the full set of character shaders. The interface is in Simplified Chinese on both platforms.

**Returning players** · Close Chimeward 1.0.0 first. The Windows game copies valid records from `%APPDATA%\Chimeward` into missing slots in `%APPDATA%\VoxelWonderguard`. It leaves the original directory intact. Back up both folders before moving PCs. Desktop and browser saves are independent.

## Build from source

Use the standard **Godot 4.7.2 stable** editor and matching export templates. An editor launch uses the procedural island recipes when baked scenes are absent. Regenerate the scenes after changing those recipes. The bake needs a graphics backend that preserves MultiMesh buffers.

```powershell
New-Item -ItemType Directory -Force build/windows,build/web,evidence/v11,scratch
godot --headless --path game --import
godot --path game --audio-driver Dummy --script res://qa/bake.gd
godot --headless --path game --import
godot --path game -- --guest
```

The guest session leaves your normal profile untouched. Close it before exporting. The packaging scripts use Python 3.10+ and its standard library. The optional shader recording step uses an installed Chrome browser to record the game's WebGL programs in an isolated profile. If Chrome is unavailable, omit that step to produce a working build with on-demand shader linking.

```powershell
godot --headless --path game --export-release "Windows Desktop" ../build/windows/VoxelWonderguard.exe
godot --headless --path game --export-release Web ../build/web/index.html
python tools/package.py
python tools/site.py
python tools/web_programs.py
python -m http.server 8124 --bind 127.0.0.1 --directory build/site
```

Open [the local build](http://127.0.0.1:8124/). The single-threaded browser build uses the Compatibility renderer. [Build and publish](.github/workflows/publish.yml) checks the engine downloads, runs gameplay and content tests, verifies all baked islands, packages Windows and deploys Pages from main.

[Performance and test methods](docs/Performance.md)　·　[Asset credits](docs/Credits.md)　·　[Engine and font notices](licenses/)

© seiya058904. All rights reserved for original work. Public source for inspection and personal play. See [LICENSE](LICENSE) for terms.
