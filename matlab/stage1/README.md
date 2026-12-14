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

### VM timings (GNU Octave, single core, Dec 2025)

| Step | Mode | Wall time (Octave) | ~MATLAB laptop (×5–15 faster, indicative) |
| --- | --- | --- | --- |
| `stage1_validate` | `test` (L=24) | 95 s | 10–20 s |
| `stage1_validate` | `quick` (L=40) | 400 s | 30–80 s |
| `stage1_run` | `test` | 125 s | 15–40 s |
| `stage1_run` | `quick` | (see PR; geom+walk) | ~30–90 min target with 16 workers |

Octave is not representative of MATLAB `parfor` throughput; use it for logic checks only.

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
- `stage1_validate.m` — gate script  
- `stage1_run.m` — modest science campaign  
- `run_void_walkers.m` — `RW3D_P_SP` wrapper (unchanged physics)  
- `analyze_stage1.py` — CSV → `p_c(κ)`, `p_c′(κ)`, bootstrap CIs  