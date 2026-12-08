<div align="center">

<img src=".github/assets/banner.svg" alt="Modified LARP build for Arch Linux, Wine and NVIDIA RTX" width="100%">

<br>

[![LARP 1.2.4](https://img.shields.io/badge/LARP-1.2.4-ff4f8b?style=for-the-badge)](#-whats-different-from-upstream)
[![Shadow fix](https://img.shields.io/badge/shadow%20fix-PR%20%233121-ffb347?style=for-the-badge)](#-whats-different-from-upstream)
![Arch Linux](https://img.shields.io/badge/Arch%20Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)
![Wine](https://img.shields.io/badge/Wine-GE--Proton%2011-800000?style=for-the-badge&logo=wine&logoColor=white)
![Tested on RTX 4080](https://img.shields.io/badge/tested-RTX%204080-76B900?style=for-the-badge&logo=nvidia&logoColor=white)

**LARP 1.2.4 with the NVIDIA tiled-shadow fix, plus the Wine launcher, presets and VRAM watchdog to play it on Arch Linux.**

**English** · [Español](README.es.md) · [Windows version →](https://github.com/Tarzan-1740/build_larp_modificada_win11)

[Features](#-features) · [Results](#-results) · [Install](#-install) · [Usage](#-usage) · [Changes](#-whats-different-from-upstream) · [Verify](#-verify-it-yourself) · [FAQ](#-faq) · [Credits](#-credits)

</div>

> [!NOTE]
> This is a personal setup. The launchers expect everything under `~/proyectos/gta6-pc/` and a Wine prefix that
> isn't included. The game isn't included either; you need your own copy.

## ✨ Features

- 🧩 **Checkerboard shadows fixed.** PR #3121 plus one line from #432 change how the tiled-shadow shaders are
  translated for NVIDIA GPUs, so sunlit areas stop rendering as a grid of dark and light squares.
- 🚀 **About twice the fps** of the previous engine (victory-nv) at the same spot with the same settings.
- 🎮 **One-word launcher.** `gta6` starts the recommended preset; `gta6 <mode>` switches console profile,
  resolution, fps cap or frame generation.
- 🧠 **VRAM watchdog.** It warns at 15,000 MiB and closes the game at 15,800, before a full GPU makes the NVIDIA
  driver eat system RAM until you reboot.
- 💾 **Settings profiles.** Whatever you change in F10 is saved back to its profile when you quit.
- ⚡ **Shader precompilation.** One pass builds the ~88,700 pipelines the game creates, so each one then loads in
  about 5 ms instead of stuttering in game.
- 📝 **Session logs.** Every session keeps its log and a per-second VRAM log (the last 20).

<img src=".github/assets/shadow-fix.svg" alt="Before: sunlit ground shows a checkerboard of dark and light tiles. After: clean shadows." width="100%">

<sub>Illustration. On NVIDIA, LARP 1.2.4 drew sunlit areas as a checkerboard of wrongly shadowed tiles. With
PR #3121 they render clean.</sub>

## 📊 Results

<img src=".github/assets/fps.svg" alt="Real fps at the same spot: victory-nv about 24, LARP about 46" width="100%">

Measured with this setup (RTX 4080, real fps without frame generation):

| Setup | Real fps | Where |
|---|---|---|
| ⭐ `gta6`: Series X settings · 1440p · DLSS Quality · cap 60 | 32–40 (13.1 GB VRAM) | Interior, 2026-12-08 |
| `gta6 seriess`: Series S settings, same output | ~38 | Same spot |
| Series S settings · 1080p · DLSS Quality · cap 60 | ~46 (~92 with driver FG) | Prison, 2026-12-07 |

## 📋 Requirements

| | Tested with |
|---|---|
| **Distro** | Arch Linux (CachyOS) with Hyprland |
| **GPU** | NVIDIA RTX 4080, 16 GB |
| **Wine** | GE-Proton11-14, a prefix with vkd3d-proton and dxvk-nvapi (DLSS needs it) |
| **Tools** | `nvidia-smi`, MangoHud, `python3`; `hyprctl` and `notify-send` for the VRAM watchdog |
| **Disk** | Up to ~14 GB for the driver's shader cache, plus LARP's pipeline cache |

## 📥 Install

```sh
git clone https://github.com/Tarzan-1740/build_larp_modificada_arch && cd build_larp_modificada_arch
P=~/proyectos/gta6-pc
mkdir -p "$P/bin" "$P/data-larp/perfiles" "$P/streamline" "$P/fidelityfx" ~/.local/bin
cp -r bin/larp-l124-p6 "$P/bin/"
cp lanzadores/victory-larp.sh lanzadores/precompilar-larp.sh LEEME.md "$P/"
install -m 755 lanzadores/gta6 ~/.local/bin/gta6
cp --update=none perfiles/*.ini "$P/data-larp/perfiles/"   # keeps your F10 changes
cp dll/streamline/* "$P/streamline/"
cp dll/fidelityfx/* "$P/fidelityfx/"
```

Then open `~/proyectos/gta6-pc/victory-larp.sh` and check three things:

- `GAME=`: the Wine path (`Z:\…`) to the folder with `game_scarlett_master.exe`.
- `WINE=` and `WINEPREFIX=`: your GE-Proton build and your prefix (by default `prefix14/pfx` inside the project).
- `VKD3D_FILTER_DEVICE_NAME`: set it to your GPU's name if it isn't an RTX 4080.

<details>
<summary><b>Where everything goes</b></summary>

<br>

```
build_larp_modificada_arch/
├── bin/larp-l124-p6/          → ~/proyectos/gta6-pc/bin/
│   ├── larp.exe, larp.pdb     the compatibility layer and its symbols (built from codigo)
│   ├── d3dcompiler_47.dll
│   ├── shader-replace/        replacement shaders (generated from codigo)
│   └── COMMIT                 the exact source commit
├── lanzadores/
│   ├── gta6                   → ~/.local/bin/
│   ├── victory-larp.sh        → ~/proyectos/gta6-pc/   LARP under Wine
│   └── precompilar-larp.sh    → ~/proyectos/gta6-pc/   shader precompilation
├── perfiles/                  → ~/proyectos/gta6-pc/data-larp/perfiles/
│   ├── serie.ini              the profile every mode uses
│   └── ultra.ini              broken: dot grid on the ground and a full GPU
├── dll/streamline/            → ~/proyectos/gta6-pc/streamline/   NVIDIA DLSS
├── dll/fidelityfx/            → ~/proyectos/gta6-pc/fidelityfx/   AMD FSR
├── LEEME.md                   → ~/proyectos/gta6-pc/   the full guide (Spanish)
└── SHA256SUMS.txt             hashes of every binary
```

Not included: the game, saves, shader caches, Wine (GE-Proton, the custom `wineserver` and the prefix) and
`victory-nv.sh`, which `gta6 nv` uses.

</details>

## 🎮 Usage

| Command | What it does |
|---|---|
| ⭐ `gta6` | Series X settings, 1440p, DLSS Quality + driver frame generation, cap 60, MangoHud |
| `gta6 seriex` | Same as `gta6` |
| `gta6 seriess` | Series S settings: lower quality, more fps |
| `gta6 rapido` | DLSS Performance: renders at 720p, outputs 1440p |
| `gta6 1080` | 1080p output |
| `gta6 40` | Cap at 40: fewer fps but steadier |
| `gta6 30` | The game's own cap: a locked 30 (60 on screen with frame generation) |
| `gta6 sinfg` | No frame generation, so no warped frames when you turn |
| `gta6 nv` | The previous engine, victory-nv (not included) |
| `gta6 ayuda` | Lists every mode |

Any launcher variable can go in front of the command:

| Variable | Effect |
|---|---|
| `VERSION=larp-l124-p3` | LARP 1.2.4 without the shadow fix (same cache) |
| `LARP_RESOLUTION=3840x2160` | Another output resolution |
| `LARP_FRAME_RATE=40` | Another fps cap |
| `LARP_PIPELINE_WAIT_MS=8` | Less stutter when you reach new places |
| `TOPE_STREAMING=0` | The game's own texture streaming budget instead of 4,000 MB |
| `VRAM_CIERRE=0` | The watchdog only warns, it doesn't close the game |
| `LARP_MANGOHUD=0` | No MangoHud (in game, <kbd>Left Shift</kbd> + <kbd>F1</kbd> hides it) |

In game: <kbd>F10</kbd> LARP settings, <kbd>F9</kbd> performance overlay. Quit with the window's close button:
compiled pipelines are written in the background and get lost if the game is killed.

### ⚡ Precompiling shaders

Run this after an NVIDIA driver update or a build change, and don't play while it runs (after a new driver it takes
about 2 hours):

```sh
PRIORIDAD=-11 ~/proyectos/gta6-pc/precompilar-larp.sh
```

`PRIORIDAD=-11` puts it ahead of Discord and other apps but behind the desktop, so the PC stays responsive.

## 🔍 What's different from upstream

Base: LARP `release/linux-v1.2.4` (`467490690`). These commits go on top, oldest first. The source is on the
[`codigo` branch](../../tree/codigo).

| Commit | Author | Change |
|---|---|---|
| `f51ff5c` | tarzan | `LARP_INPUT_SCRIPT_FROM_INPUT=1`: input-script timings count from the end of the pipeline hold |
| `27ec7b2` | tarzan | `LARP_LAZY_PIPELINES=1`: build a pipeline at its first draw or dispatch |
| `478befc` | tarzan | With lazy pipelines, compute pipelines are still all built during the menu hold |
| `95ced01` | tarzan | `LARP_PRELOAD_LOAD_BLOBS=1`: build blob-only pipelines straight from their blob |
| `847c0e7` | shapeaep | **PR #3121**: mark the packed cascade tile word with an atomic OR |
| `586377f` | Bruno Magalhães | **PR #3121**: guarded tiled-shadow IR and six routes from #432 |
| `cfb24d5` | shapeaep | **PR #3121**: pair the ten remaining wave32 tile writers, keeping their fallback |
| `244127d` | shapeaep | **PR #3121**: mark both cascade votes and the packed tile word atomically |
| `f06f1be` | tarzan (line by BenjaminEmag) | The `WaveWide` line from #432 for `CS_RTConstantCostShadowsTileClassificationNormalCones` |

The four pipeline patches only turn on through their environment variable, so with defaults they change nothing
(`victory-larp.sh` turns on `LARP_LAZY_PIPELINES`). `bin/larp-l124-p6/COMMIT` records the exact source commit, and
`shader-replace/` was regenerated from it. Build history: [`CHANGELOG.md`](CHANGELOG.md).

## 🔐 Verify it yourself

From the repo folder:

```sh
sha256sum -c SHA256SUMS.txt
```

`larp.exe` has the same hash as the one in the Windows repo. To build it yourself from `codigo`:

```sh
XWIN_ACCEPT_LICENSE=1 cargo xwin build --release -p larp --target x86_64-pc-windows-msvc
```

## ❓ FAQ

<details>
<summary><b>It's stuck on the menu and won't let me press anything</b></summary>

<br>

It's compiling. This happens with a new build or after a driver update. Wait; afterwards it takes about 10–15 s.
Running the precompilation once avoids it.

</details>

<details>
<summary><b>The first minute runs at 1–2 fps</b></summary>

<br>

The driver's shader cache is empty, which happens after a crash or after the GPU filled up. It refills by itself
and the next session runs fine. Each launcher keeps its own cache (`glcache/larp`) because the driver's default
one wipes itself when it passes ~1 GiB.

</details>

<details>
<summary><b>The game closed by itself</b></summary>

<br>

Check `logs/gta6-<date>.vram`: if the watchdog closed it, the last line says the GPU was full. Otherwise,
`logs/gta6-<date>.log` shows what the GPU was doing when it stopped.

</details>

<details>
<summary><b>Can I keep Blender open while I play?</b></summary>

<br>

No. A Blender render and the game at the same time filled the VRAM, corrupted the NVIDIA driver and froze the
whole PC. `precompilar-larp.sh` won't even start while Blender is open.

</details>

<details>
<summary><b>Should I use the ultra profile?</b></summary>

<br>

No. `PERFIL=ultra gta6` drew a dot grid on the ground, ran at 23–27 fps and filled the GPU. Ray-traced shadows on
ultra hung the game while loading, so even the ultra profile leaves them at their defaults.

</details>

## 🙏 Credits

- **LarpCity and the LARP contributors** for the compatibility layer.
- **shapeaep** and **Bruno Magalhães** for PR #3121, the tiled-shadow fix.
- **BenjaminEmag** for the `WaveWide` line from #432.
- **Tarzan-1740** for the pipeline patches, the launchers and the presets.
- **GloriousEggroll** (GE-Proton) and the **vkd3d-proton**, **dxvk-nvapi** and **MangoHud** projects.
- **NVIDIA** (DLSS, Streamline) and **AMD** (FidelityFX) for the redistributable components, which keep their own
  licenses (see `dll/streamline/license.txt`).

## ⚖️ Disclaimer

Not affiliated with or endorsed by Rockstar Games, Take-Two Interactive, NVIDIA or AMD. No game files are included.
