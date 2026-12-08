# Changelog

Builds are named `larp-<base>-p<N>`: the LARP base they start from and their patch level. Each one lives in
`~/proyectos/gta6-pc/bin/<build>/` and the launchers pick it with `VERSION=<build>`.

## `larp-l124-p6` · 2026-12-08 · current

### Fixed

- Checkerboard shadows and lights in sunlit areas on NVIDIA GPUs: the four commits of PR #3121 plus the
  `WaveWide` line from #432 for `CS_RTConstantCostShadowsTileClassificationNormalCones`. Checked in a scene where
  `p3` drew stepped light across a face.

### Changed

- `shader-replace/` regenerated from this source.
- The launchers' default build since 2026-12-08 01:08. It shares its cache with `larp-l124-p3`, so going back is
  just `VERSION=larp-l124-p3`.

There is no `p5`.

## `larp-l124-p4` · 2026-12-07

### Added

- `LARP_PRELOAD_LOAD_BLOBS=1` builds each blob-only pipeline from its blob instead of skipping it. Used to check
  that the precompilation is warm: all 88,749 pipelines in 43 s, about 5 ms each.

## `larp-l124-p3` · 2026-12-07

### Changed

- Rebased on LARP `release/linux-v1.2.4`: **+6.5 % fps** over `larp-4541604-p3` in interleaved runs. The
  launchers' default since 2026-12-07 22:50.
- Its own pipeline cache (`cache-larp124/`): translations and blobs from different LARP bases must not mix.

## `larp-4541604-p3` · 2026-12-07

### Added

- First LARP build, on LARP `main` (`4541604`): **~46 real fps** against ~24 with victory-nv `nv-80` at the same
  spot and settings.
- `p1`: `LARP_INPUT_SCRIPT_FROM_INPUT=1` for scripted test runs.
- `p2`: `LARP_LAZY_PIPELINES=1` builds each pipeline the first time it's used, instead of all ~80,000 on the first
  start (hours under Wine).
- `p3`: with lazy pipelines, the 2,682 compute pipelines are still all built at the start, in parallel.
