#!/usr/bin/env python3
"""Summarise Stage 1 CSV outputs: p_c(kappa), p_c'(kappa), alpha crossings vs walk length."""
from __future__ import annotations

import argparse
import re
from pathlib import Path

import numpy as np
import pandas as pd


def cross_alpha(p: np.ndarray, a: np.ndarray, thr: float = 0.5) -> float:
    p = np.asarray(p, float)
    a = np.asarray(a, float)
    s = np.sign(a - thr)
    idx = np.where(np.diff(s) < 0)[0]
    if idx.size == 0:
        return float("nan")
    i = idx[0]
    da = a[i + 1] - a[i]
    if da == 0:
        return float(p[i])
    return float(p[i] + (thr - a[i]) * (p[i + 1] - p[i]) / da)


def bootstrap_mean(x: np.ndarray, n_boot: int = 2000, seed: int = 0) -> tuple[float, float, float]:
    x = x[np.isfinite(x)]
    if x.size == 0:
        return float("nan"), float("nan"), float("nan")
    rng = np.random.default_rng(seed)
    boots = [np.mean(rng.choice(x, size=x.size, replace=True)) for _ in range(n_boot)]
    lo, hi = np.percentile(boots, [16, 84])
    return float(np.mean(x)), float(lo), float(hi)


def analyse_geom(df: pd.DataFrame, out_dir: Path) -> pd.DataFrame:
    rows = []
    for (kappa, L), g in df.groupby(["kappa", "L"]):
        for col, label in [
            ("pc_occ_wrap", "occ_wrap"),
            ("pc_void_wrap", "void_wrap"),
            ("pc_void_span_z", "void_span_z"),
        ]:
            m, lo, hi = bootstrap_mean(g[col].to_numpy())
            rows.append(
                dict(kappa=kappa, L=L, metric=label, mean=m, ci_lo=lo, ci_hi=hi, n_seed=int(len(g)))
            )
    summary = pd.DataFrame(rows)
    summary.to_csv(out_dir / "geom_thresholds_summary.csv", index=False)
    return summary


def analyse_walk(df: pd.DataFrame, out_dir: Path) -> pd.DataFrame:
    alpha_cols = [c for c in df.columns if c.startswith("alpha_LW")]
    lw_pat = re.compile(r"alpha_LW(\d+)")
    lw_vals = sorted(int(lw_pat.match(c).group(1)) for c in alpha_cols)

    rows = []
    for (kappa, seed), g in df.groupby(["kappa", "seed"]):
        p = g["p"].to_numpy()
        for lw in lw_vals:
            col = f"alpha_LW{lw}"
            if col not in g.columns:
                continue
            a = g[col].to_numpy()
            rows.append(
                dict(
                    kappa=kappa,
                    seed=seed,
                    LW=lw,
                    pc_prime=cross_alpha(p, a),
                )
            )
    cross = pd.DataFrame(rows)
    cross.to_csv(out_dir / "walk_pc_by_seed.csv", index=False)

    summ_rows = []
    for (kappa, lw), g in cross.groupby(["kappa", "LW"]):
        m, lo, hi = bootstrap_mean(g["pc_prime"].to_numpy(), seed=int(kappa * 1000 + lw))
        summ_rows.append(dict(kappa=kappa, LW=lw, pc_prime_mean=m, ci_lo=lo, ci_hi=hi, n_seed=len(g)))
    summary = pd.DataFrame(summ_rows)
    summary.to_csv(out_dir / "walk_pc_summary.csv", index=False)
    return summary


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--dir",
        type=Path,
        default=Path(__file__).resolve().parent / "output",
        help="folder containing geom_thresholds.csv and walk_alpha.csv",
    )
    args = ap.parse_args()
    out_dir = args.dir
    geom_path = out_dir / "geom_thresholds.csv"
    walk_path = out_dir / "walk_alpha.csv"

    if geom_path.is_file():
        analyse_geom(pd.read_csv(geom_path), out_dir)
        print(f"Wrote {out_dir / 'geom_thresholds_summary.csv'}")
    else:
        print(f"Skip geom: missing {geom_path}")

    if walk_path.is_file():
        analyse_walk(pd.read_csv(walk_path), out_dir)
        print(f"Wrote {out_dir / 'walk_pc_summary.csv'} and walk_pc_by_seed.csv")
    else:
        print(f"Skip walk: missing {walk_path}")


if __name__ == "__main__":
    main()