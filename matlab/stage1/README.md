# Stage 1 pipeline (corrected lattices + walk convergence)

This folder is a **self-contained** MATLAB path for reviewer-response reruns. It does **not** modify the legacy production scripts (`generate_kappa_mixed_lattice.m`, `RW3D_FSS_study.m`, etc.) that produced the current paper numbers.

## What changed (vs legacy)

| Topic | Legacy | Stage 1 |
| --- | --- | --- |
| Growth frontier | Open boundaries, 25 % batch adds | **Periodic** 6-neighbour frontier; **one site per step** |
| p-grid | Nested cumulative calls re-seed per Δp | **Fixed addition order**; occupancy at `p` = first `round(p L³)` sites |
| κ definition | `(1−κ)·Δn` seeds per cumulative step, then batches | **Per-site nucleation** prob. `(1−κ)`, else frontier; κ=0/1 limits match Bernoulli / single-seed Eden |
| Spanning checks | Separate script / grid from walkers | **Same `kappa_lattice_pbc` object** for walkers and geometry |
| Walk length | `LW ∝ L²` in `RW3D_FSS_study.m` | **`LW` chosen explicitly**; optional convergence sweep at fixed `L` |

### Spanning criteria (stated explicitly)

- **Periodic (torus) wrap** (`torus_wraps_6`): 6-connected cluster whose unwrapped BFS places the same site at inconsistent offsets — matches the topology of `RW3D_P_SP` (periodic void hops).
- **Open face span** (`span_face_open_6`): 6-connected cluster touching opposite faces along an axis (Image Processing Toolbox `bwlabeln` when available). Reported for comparison to earlier geometric checks; **microrheology comparison should use torus void wrap** for consistency with the walk.

Occupied-phase **`p_c`**: upward crossing of `occ_wrap`. Void gel point **`p_c′`**: downward crossing of `void_wrap` (void loses torus wrap as occupation increases).

## Lattice registry (reproducible geometric FSS)

`git_commit` in the registry is read from `.git/HEAD` (no `git` subprocess — safe on macOS without Xcode licence).

Deterministic seeds (**common across κ** at fixed `(L, replica)`):

```text
seed = 1_000_000 * replica + L    % see stage1_lattice_seed.m
```

Each build uses `RandStream('Threefry')` (or `mrg32k3a`) via `stage1_rand_stream` — not the global `rng`, so **`parfor` is deterministic**.

```matlab
parpool('local', 16);
stage1_geom_fss('quick');          % smoke → output/lattice_registry.csv
stage1_geom_fss('full');            % incremental parfeval; largest L first
stage1_geom_fss('full', 'L_list', [400], 'n_workers', 6);
stage1_geom_fss('SaveAddIdx', true); % also save pkg mats (~32 MB per L=200 lattice)
pkg = lattice_from_registry(row);  % verify add_idx_hash
```

Analysis:

```bash
python3 matlab/stage1/analyze_geom_fss.py --dir matlab/stage1/output
```

## Walk separatrix (`stage1_walk_conv`)

Uses **`lattice_registry.csv`** rows only (`lattice_from_registry`, **`add_idx_hash_v2`** hex fingerprint verified; legacy `add_idx_hash` is ignored when saturated). Pre-build fills missing `add_idx_hash_v2` into the registry and writes `output/lattice_cache/*.mat`. Incremental **`walk_registry.csv`** with a resume key that includes **`NW`, `T_sim`, `wait`, `n_tsample`, `tag_mode`**. One **`.mat` per task** under `msd_dir` with log-spaced `t_samples` and per-class (`all` / wrapping-start / finite-start) sums of `r²`, `r⁴`, and counts (no trajectories).

Options (high level): explicit **`T_sim`** (default `max(LW_list)/10`); **`wait=[mu sigma]`** (`[0 0]` = blind-ant control, no trapping); **`p_list`** or **`p_window` + `p_step` + `p_anchor_offsets`** about each κ’s registry-mean void threshold; **`n_tsample`** (default 150); **`L_list`** vector.

```matlab
stage1_walk_conv('quick', 'n_workers', 8);
```

**Production (long runs — do not start casually):**

```matlab
% (A) Trapping walk, separatrix grid
stage1_walk_conv('L_list', [100, 200], 'kappa_list', [0, 0.6], 'replicas', 1:8, ...
    'NW', 1000, 'T_sim', 1e6, 'p_window', 0.02, 'p_step', 0.0025, ...
    'p_anchor_offsets', [-0.06, -0.04, 0.04, 0.06], ...
    'walk_registry', 'output/walk_registry_long.csv', 'msd_dir', 'output/walk_long', ...
    'n_workers', 16);

% (B) Blind-ant control (same lattice/p grid, separate registry/output)
stage1_walk_conv('L_list', 100, 'kappa_list', 0, 'replicas', 1:8, ...
    'NW', 1000, 'T_sim', 1e6, 'wait', [0, 0], 'p_window', 0.02, 'p_step', 0.0025, ...
    'p_anchor_offsets', [-0.06, -0.04, 0.04, 0.06], ...
    'walk_registry', 'output/walk_registry_blind.csv', 'msd_dir', 'output/walk_blind', ...
    'n_workers', 16);
```

(First argument is **not** a mode unless it is `full`, `quick`, or `test`.)

**Memory:** Each worker loads one cached lattice (`output/lattice_cache/`, built **once per (L,κ,replica)** before walk tasks). Measured on M3 Max / 64 GB: **~3.2 GB peak RSS per worker** at L=200 with `lattice_from_registry` (one copy of `add_idx`). Avoid rebuilding the lattice per `p` — the driver pre-builds caches serially, then workers only `load` + `kappa_lattice_at_p`. For **64 GB RAM**, use **`n_workers` ≤ 12** (16 workers can force heavy swap). Optional: `'max_mem_gb', 64` warns if `n_workers×3.2` exceeds the budget.

**Walker RNG memory:** `stage1_rw3d_psp_accumulate` draws move directions in **chunks of 10⁶ steps** (`uint8`, size `chunk×NW`), not a full `T×NW` double matrix. For **`T_sim` ≤ 10⁶** this matches the previous stream order (bit-identical). For **`T_sim` > 10⁶**, trapping-wait normals are drawn **between** chunks (statistically equivalent, not bitwise identical to one upfront `T×NW` block).

**Per-task wall time (MATLAB, one worker, NW=1000, T\_sim=10⁶):** walk ≈ **70 s**; labelling ≈ **0.5 s**; **cache load** ≈ **1–5 s** at L=200 (vs **~60 s** regrowth). **≈75–85 s** per task at L=100/200 → **672 tasks on 12 workers ≈ 1.3–1.5 h** for run (A). `stage1_walk_bench_one(L, NW, T_sim)` reports label + tag + walk; lattice cache timing is in CI (`lattice cache L=… rebuild vs load`).

Analysis:

```bash
python3 matlab/stage1/analyze_walk_separatrix.py \
  --walk matlab/stage1/output/walk_registry_long.csv \
  --msd-dir matlab/stage1/output/walk_long \
  --out matlab/stage1/output/separatrix
```

Legacy fixed-window gel-point script (older registry columns): `analyze_walk_conv.py`. Physics: local **`α(t) = d ln⟨r²⟩/d ln t`** and drift-zero in **`p`** (not α=0.5 at fixed LW). `run_void_walkers` / deprecated `stage1_run` walk arm expect **`bw` = occupied** lattice (void hops on `~bw`).

Registry columns: `L`, `kappa`, `replica`, `seed`, `rng_type`, `git_commit`, `p_max`, `p_cap`, `n_built`, `add_idx_hash` (**decimal string**, uint64-safe), site-resolved `n_*` / `p_*` for torus occ-wrap, void-wrap loss, open spans (x,y,z, any, all). Rows append **per completed task** (safe to kill / resume).

## Run order (MATLAB + `parpool` ≈ 16 workers)

```matlab
cd('matlab/stage1');   % or full path to this folder
setup_stage1_path();

stage1_validate('quick');      % ~2–10 min  (smoke)
stage1_validate;               % ~15–45 min (gate; run before science)
stage1_run('quick');           % ~10–30 min (pipeline smoke)
stage1_run;                      % few hours at modest settings below
```

Analysis (no MATLAB required):

```bash
python3 matlab/stage1/analyze_stage1.py --dir matlab/stage1/output
```

### Expected wall times (`stage1_run`, 16 workers, order-of-magnitude)

| Step | `stage1` defaults | Dominant cost |
| --- | --- | --- |
| `stage1_validate` | < 1 h | Lattice builds + wrap checks at L=80 |
| Geom arm | ~0.5–1.5 h | κ=1 growth to high p at L=200 |
| Walk arm | ~1–3 h | `NW=3000`, `T_sim=max(LW)/10` at L=100 |

Tune down `NW`, `N_SEED_*`, or `LW_LIST` in `stage1_run.m` if needed.

## Outputs (`matlab/stage1/output/`)

| File | Contents |
| --- | --- |
| `geom_thresholds.csv` | Per seed: `pc_occ_wrap`, `pc_void_wrap`, open-boundary span estimates |
| `geom_thresholds_summary.csv` | Bootstrap mean ± 68 % CI vs `L`, κ (from Python) |
| `walk_alpha.csv` | `alpha(p)` at several `LW` from prefixes of one long walk |
| `walk_pc_summary.csv` | `p_c′(LW)` mean ± CI — identify long-walk plateau |

## Validation tolerances (`stage1_validate`)

At L=80 (modest mode): occupied `p_c` ≈ **0.3116 ± 0.025**, void `p_c′` ≈ **0.688 ± 0.025** (torus wrap). κ=0.99 void threshold spread across three p-grids **< 0.012** (per seed, then max over seeds).

## File map

- `kappa_lattice_pbc.m` / `kappa_lattice_at_p.m` — lattice source of truth  
  - Nucleation: Fenwick tree → **k-th smallest void** in O(log N) (same RNG draw as sorted `find(~occ)`).  
  - Frontier: **swap-with-last** removal in O(1); frontier list order differs from the pre-`5e8b627` scan, so **`add_idx` changes for κ>0** (κ=0 `randperm` unchanged). Locked by `stage1_kappa_addidx_regression` (**MATLAB Threefry** vs **Octave `rng`** use different REF constants).  
- `stage1_validate.m` — gate script  
- `stage1_run.m` — modest science campaign  
- `run_void_walkers.m` — `RW3D_P_SP` wrapper (unchanged physics)  
- `analyze_stage1.py` — CSV → `p_c(κ)`, `p_c′(κ)`, bootstrap CIs  