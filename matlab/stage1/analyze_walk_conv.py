#!/usr/bin/env python3
"""Walk gel-point p_c'(LW) from walk_registry vs geometric void-wrap thresholds."""
from __future__ import annotations

import argparse
import re
from pathlib import Path

import numpy as np
import pandas as pd

# Same criterion as analyze_stage1.py: alpha(p) downward crossing of 0.5 (void trapping).
ALPHA_PC_THRESHOLD = 0.5


def cross_alpha(p: np.ndarray, a: np.ndarray, thr: float = ALPHA_PC_THRESHOLD) -> float:
    p = np.asarray(p, float)
    a = np.asarray(a, float)
    s = np.sign(a - thr)
    idx = np.where(np.diff(s) < 0)[0]
    if idx.size == 0:
        return float("nan")
    i = int(idx[0])
    da = a[i + 1] - a[i]
    if da == 0:
        return float(p[i])
    return float(p[i] + (thr - a[i]) * (p[i + 1] - p[i]) / da)


def bootstrap_mean(x: np.ndarray, n_boot: int = 2000, seed: int = 0) -> tuple[float, float, float]:
    x = x[np.isfinite(x)]
    if x.size == 0:
        return float("nan"), float("nan"), float("nan")
    rng = np.random.default_rng(seed)
    boots = [float(np.mean(rng.choice(x, size=x.size, replace=True))) for _ in range(n_boot)]
    lo, hi = np.percentile(boots, [16, 84])
    return float(np.mean(x)), float(lo), float(hi)


def lw_cols(df: pd.DataFrame) -> list[tuple[int, str]]:
    pat = re.compile(r"alpha_LW(\d+)")
    out = []
    for c in df.columns:
        m = pat.match(c)
        if m:
            out.append((int(m.group(1)), c))
    return sorted(out)


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--walk", type=Path, default=Path("matlab/stage1/output/walk_registry.csv"))
    p.add_argument("--lattice", type=Path, default=Path("matlab/stage1/output/lattice_registry.csv"))
    p.add_argument("--dir", type=Path, default=Path("matlab/stage1/output"))
    args = p.parse_args()
    out_dir = args.dir
    out_dir.mkdir(parents=True, exist_ok=True)

    wdf = pd.read_csv(args.walk)
    lw_pairs = lw_cols(wdf)
    rows = []
    for (kappa, replica), g in wdf.groupby(["kappa", "replica"]):
        g = g.sort_values("p")
        p = g["p"].to_numpy()
        for lw, col in lw_pairs:
            pc = cross_alpha(p, g[col].to_numpy())
            rows.append(dict(kappa=kappa, replica=replica, LW=lw, pc_prime_walk=pc))
    cross = pd.DataFrame(rows)
    cross.to_csv(out_dir / "walk_pc_by_replica.csv", index=False)

    summ = []
    for (kappa, lw), g in cross.groupby(["kappa", "LW"]):
        m, lo, hi = bootstrap_mean(g["pc_prime_walk"].to_numpy(), seed=int(kappa * 1000 + lw))
        summ.append(dict(kappa=kappa, LW=lw, pc_prime_mean=m, ci_lo=lo, ci_hi=hi, n_rep=len(g)))
    summary = pd.DataFrame(summ)
    summary.to_csv(out_dir / "walk_pc_summary.csv", index=False)

    geom = {}
    if args.lattice.exists():
        ldf = pd.read_csv(args.lattice)
        for (kappa, L), g in ldf.groupby(["kappa", "L"]):
            geom[(kappa, L)] = float(g["p_void_wrap"].mean())

    lines = [
        "Walk p_c' from alpha(p) crossing 0.5 (void trapping; same as analyze_stage1.py).",
        f"Files: {args.walk.name}, optional lattice {args.lattice.name}",
    ]
    for kappa in sorted(wdf["kappa"].unique()):
        L = int(wdf.loc[wdf["kappa"] == kappa, "L"].iloc[0])
        gthr = geom.get((kappa, L), float("nan"))
        sub = summary[summary["kappa"] == kappa]
        if sub.empty:
            continue
        lw_max = sub["LW"].max()
        row = sub.loc[sub["LW"] == lw_max].iloc[0]
        lines.append(
            f"kappa={kappa} L={L}: geom void-wrap mean p_c'={gthr:.4f}; "
            f"walk p_c'(LW={lw_max})={row['pc_prime_mean']:.4f} "
            f"[{row['ci_lo']:.4f},{row['ci_hi']:.4f}]"
        )
    text = "\n".join(lines) + "\n"
    (out_dir / "walk_conv_summary.txt").write_text(text, encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()