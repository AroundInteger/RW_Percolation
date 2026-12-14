#!/usr/bin/env python3
"""Finite-size scaling analysis for Stage 1 lattice_registry.csv."""
from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
import pandas as pd


def bootstrap_mean(x: np.ndarray, n_boot: int = 2000, seed: int = 0) -> tuple[float, float, float]:
    x = np.asarray(x, float)
    x = x[np.isfinite(x)]
    if x.size == 0:
        return float("nan"), float("nan"), float("nan")
    rng = np.random.default_rng(seed)
    boots = [float(np.mean(rng.choice(x, size=x.size, replace=True))) for _ in range(n_boot)]
    lo, hi = np.percentile(boots, [16, 84])
    return float(np.mean(x)), float(lo), float(hi)


def fit_pc_infinity(L: np.ndarray, p: np.ndarray) -> dict:
    """p_c(L) = p_inf + a * L^{-1/nu}  (one free exponent nu, two linear coeffs in transformed basis)."""
    L = np.asarray(L, float)
    p = np.asarray(p, float)
    m = np.isfinite(L) & np.isfinite(p) & (L > 0)
    L, p = L[m], p[m]
    if L.size < 2:
        return dict(p_inf=float("nan"), a=float("nan"), nu=float("nan"), rms=float("nan"))
    best = None
    nu_grid = np.linspace(0.3, 2.5, 50)
    for nu in nu_grid:
        x = L ** (-1.0 / nu)
        A = np.column_stack([np.ones_like(x), x])
        coef, _, _, _ = np.linalg.lstsq(A, p, rcond=None)
        pred = A @ coef
        rms = float(np.sqrt(np.mean((p - pred) ** 2)))
        if best is None or rms < best["rms"]:
            best = dict(p_inf=float(coef[0]), a=float(coef[1]), nu=float(nu), rms=rms)
    return best


def fit_width_exponent(L: np.ndarray, width: np.ndarray) -> dict:
    """width(L) ~ b * L^{-1/nu_w} on log-log."""
    L = np.asarray(L, float)
    w = np.asarray(width, float)
    m = np.isfinite(L) & np.isfinite(w) & (L > 0) & (w > 0)
    L, w = L[m], w[m]
    if L.size < 2:
        return dict(b=float("nan"), nu_w=float("nan"), rms_log=float("nan"))
    lx = np.log(L)
    ly = np.log(w)
    slope, intercept = np.polyfit(lx, ly, 1)
    nu_w = -1.0 / slope if slope != 0 else float("nan")
    pred = intercept + slope * lx
    rms = float(np.sqrt(np.mean((ly - pred) ** 2)))
    return dict(b=float(np.exp(intercept)), nu_w=float(nu_w), rms_log=rms)


def analyse_registry(df: pd.DataFrame, out_dir: Path) -> None:
    metrics = [
        ("p_occ_wrap", "occ_wrap"),
        ("p_void_wrap", "void_wrap"),
        ("p_void_span_z", "void_span_z"),
    ]

    by_kappa_rows = []
    fss_rows = []
    width_rows = []

    for kappa, gk in df.groupby("kappa"):
        for col, label in metrics:
            summ = []
            for L, gL in gk.groupby("L"):
                vals = gL[col].to_numpy()
                m, lo, hi = bootstrap_mean(vals, seed=int(L + 1000 * kappa))
                w = float(np.std(vals, ddof=1)) if np.isfinite(vals).sum() > 1 else float("nan")
                summ.append(dict(kappa=kappa, L=L, metric=label, mean=m, ci_lo=lo, ci_hi=hi, width=w, n=len(gL)))
                by_kappa_rows.append(summ[-1])
            summ_df = pd.DataFrame(summ)
            if summ_df.empty:
                continue
            fit = fit_pc_infinity(summ_df["L"].to_numpy(), summ_df["mean"].to_numpy())
            fss_rows.append(dict(kappa=kappa, metric=label, **fit))
            wfit = fit_width_exponent(summ_df["L"].to_numpy(), summ_df["width"].to_numpy())
            width_rows.append(dict(kappa=kappa, metric=label, **wfit))

    pd.DataFrame(by_kappa_rows).to_csv(out_dir / "geom_fss_by_L.csv", index=False)
    pd.DataFrame(fss_rows).to_csv(out_dir / "geom_fss_pc_fit.csv", index=False)
    pd.DataFrame(width_rows).to_csv(out_dir / "geom_fss_width_fit.csv", index=False)


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "--registry",
        type=Path,
        default=Path("matlab/stage1/output/lattice_registry.csv"),
    )
    p.add_argument("--dir", type=Path, default=Path("matlab/stage1/output"))
    args = p.parse_args()
    out_dir = args.dir
    out_dir.mkdir(parents=True, exist_ok=True)
    df = pd.read_csv(args.registry)
    analyse_registry(df, out_dir)
    print(f"Wrote geom_fss_*.csv under {out_dir}")


if __name__ == "__main__":
    main()