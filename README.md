# Modified LARP build — Linux (Arch + NVIDIA)

**English** · [Español](README.es.md) · Windows version: [build_larp_modificada_win11](https://github.com/Tarzan-1740/build_larp_modificada_win11)

LARP 1.2.4 (Linux branch) with the tiled-shadow fix from PR #3121 and a few pipeline patches, plus the launchers
and settings profiles used to run it under Wine on Arch Linux with an NVIDIA RTX card. The full guide (in
Spanish) is [`LEEME.md`](LEEME.md).

Not included: the game, saves, shader caches, or Wine (GE-Proton, the custom `wineserver` and the prefix with
vkd3d-proton).

## What's different from upstream LARP

Base: LARP `release/linux-v1.2.4` (`467490690`). Commits on top, oldest first. The source is on the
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
| `f06f1be` | tarzan | The `WaveWide` line from #432 for `CS_RTConstantCostShadowsTileClassificationNormalCones` |

The four pipeline patches are all opt-in through environment variables, so with defaults they change nothing.
The PR #3121 commits fix the checkerboard pattern in sun shadows and lights on NVIDIA GPUs. `bin/larp-l124-p6/COMMIT`
records the exact source commit, and `shader-replace/` was regenerated from it.

Build it yourself (from `codigo`):

```
XWIN_ACCEPT_LICENSE=1 cargo xwin build --release -p larp --target x86_64-pc-windows-msvc
```

Checksums for every binary are in [`SHA256SUMS.txt`](SHA256SUMS.txt). `larp.exe` has the same hash as the one in
the Windows repo.

## What goes where

| Folder | What it is | Goes to |
|---|---|---|
| `bin/larp-l124-p6/` | The build `gta6` launches | `~/proyectos/gta6-pc/bin/` |
| `lanzadores/gta6` | The play shortcut (`gta6 ayuda` lists the modes) | `~/.local/bin/` |
| `lanzadores/victory-larp.sh`, `precompilar-larp.sh` | LARP launcher under Wine, and shader precompilation | `~/proyectos/gta6-pc/` |
| `perfiles/` | Game settings: `serie.ini` (the one in use) and `ultra.ini` (broken: dot grid on the ground, fills the GPU) | `~/proyectos/gta6-pc/data-larp/perfiles/` |
| `dll/streamline/`, `dll/fidelityfx/` | DLSS (NVIDIA) and FSR (AMD) | `~/proyectos/gta6-pc/streamline/` and `fidelityfx/` |
| `LEEME.md` | The guide | `~/proyectos/gta6-pc/` |

## Playing

```
gta6           # recommended: Series X settings, 1440p, DLSS Quality + driver FG, 60 cap, MangoHud
gta6 seriess   # Series S settings (lower quality, more fps)
gta6 rapido    # DLSS Performance: renders at 720p, outputs 1440p
gta6 1080      # 1080p output
gta6 ayuda     # every mode
```

Close the game with the window's X button so the compiled pipelines get written. More details, measurements and
troubleshooting are in [`LEEME.md`](LEEME.md).
