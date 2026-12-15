#!/usr/bin/env python3
"""Local exponent alpha(t) and p-separatrix from cluster-tagged walk .mat outputs."""
from __future__ import annotations

import argparse
import csv
import re
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
from scipy.io import loadmat
from scipy.optimize import curve_fit


CLASS_NAMES = ("all", "wrap", "finite")


def read_walk_registry(path: Path) -> list[dict]:
    if not path.exists():
        return []
    with path.open(newline="") as f:
        return list(csv.DictReader(f))


def mat_moments(mat_path: Path) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    d = loadmat(mat_path, squeeze_me=True)
    t = np.asarray(d["t_samples"], dtype=float).ravel()
    sum_r2 = np.asarray(d["sum_r2"], dtype=float)
    sum_r4 = np.asarray(d["sum_r4"], dtype=float)
    count = np.asarray(d["count"], dtype=float)
    return t, sum_r2, sum_r4, count


def mean_msd(sum_r2: np.ndarray, count: np.ndarray, c: int) -> np.ndarray:
    cnt = np.maximum(count[c, :], 1.0)
    return sum_r2[c, :] / cnt


def alpha_local(t: np.ndarray, msd: np.ndarray, win_decades: float = 1.0) -> tuple[np.ndarray, np.ndarray]:
    """alpha(t) = d ln <r^2> / d ln t via sliding window in log t."""
    t = np.asarray(t, float)
    msd = np.asarray(msd, float)
    ok = (t > 0) & (msd > 0) & np.isfinite(msd)
    t = t[ok]
    msd = msd[ok]
    if t.size < 4:
        return np.array([]), np.array([])
    lt = np.log(t)
    lm = np.log(msd)
    half = 0.5 * win_decades * np.log(10.0)
    alpha = np.full_like(t, np.nan)
    for i, tc in enumerate(lt):
        m = (lt >= tc - half) & (lt <= tc + half)
        if np.sum(m) < 3:
            continue
        p = np.polyfit(lt[m], lm[m], 1)
        alpha[i] = p[0]
    return t, alpha


def alpha_drift(lt: np.ndarray, alpha: np.ndarray, late_frac: float = 0.35) -> float:
    ok = np.isfinite(alpha)
    lt = lt[ok]
    alpha = alpha[ok]
    if alpha.size < 5:
        return float("nan")
    cut = np.quantile(lt, 1.0 - late_frac)
    m = lt >= cut
    if np.sum(m) < 3:
        return float("nan")
    return float(np.polyfit(lt[m], alpha[m], 1)[0])


def bootstrap_median(x: np.ndarray, n_boot: int = 2000, seed: int = 0) -> tuple[float, float, float]:
    x = x[np.isfinite(x)]
    if x.size == 0:
        return float("nan"), float("nan"), float("nan")
    rng = np.random.default_rng(seed)
    boots = [float(np.median(rng.choice(x, size=x.size, replace=True))) for _ in range(n_boot)]
    lo, hi = np.percentile(boots, [16, 84])
    return float(np.median(x)), float(lo), float(hi)


def cross_zero(p: np.ndarray, y: np.ndarray) -> float:
    p = np.asarray(p, float)
    y = np.asarray(y, float)
    s = np.sign(y)
    idx = np.where(np.diff(s) != 0)[0]
    for i in idx:
        y0, y1 = y[i], y[i + 1]
        if y0 == 0:
            return float(p[i])
        if y0 * y1 < 0:
            w = -y0 / (y1 - y0)
            return float(p[i] + w * (p[i + 1] - p[i]))
    return float("nan")


def alpha_at_p(replica_drifts: list[tuple[float, np.ndarray]], p_grid: np.ndarray) -> np.ndarray:
    """Interpolate drift(alpha) vs p per replica, return alpha(p) on p_grid."""
    out = np.full(p_grid.shape, np.nan)
    for p0, drift in replica_drifts:
        if drift.size == 0:
            continue
        m = np.isfinite(drift)
        if np.sum(m) < 2:
            continue
        out = np.where(np.isnan(out), drift[0], out)
    return out


def msd_tail_fit(t: np.ndarray, msd: np.ndarray, y_fixed: float, d_w: float, nu: float):
    """Fit msd ~ alpha_inf + A * t^{-y/(nu*d_w)} on upper half of times."""

    def model(ti, a_inf, a_coef):
        return a_inf + a_coef * np.power(ti, -y_fixed / (nu * d_w))

    t = np.asarray(t, float)
    msd = np.asarray(msd, float)
    m = (t > 0) & (msd > 0) & np.isfinite(msd)
    t = t[m]
    msd = msd[m]
    if t.size < 8:
        return float("nan"), float("nan"), float("nan")
    cut = np.median(t)
    m2 = t >= cut
    try:
        popt, _ = curve_fit(model, t[m2], msd[m2], p0=(msd[m2].mean(), msd[0]), maxfev=8000)
        return float(popt[0]), float(popt[1]), float(y_fixed)
    except Exception:
        return float("nan"), float("nan"), float("nan")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--walk", type=Path, default=Path("matlab/stage1/output/walk_registry.csv"))
    ap.add_argument("--msd-dir", type=Path, default=Path("matlab/stage1/output/walk_msd"))
    ap.add_argument("--out", type=Path, default=Path("matlab/stage1/output/separatrix"))
    ap.add_argument("--p-ref", type=float, default=0.69, help="reference p for alpha(p_ref) table")
    ap.add_argument("--y-fixed", type=float, default=0.42)
    ap.add_argument("--d-w", type=float, default=2.41)
    ap.add_argument("--nu", type=float, default=0.875)
    args = ap.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)

    rows = read_walk_registry(args.walk)
    if not rows:
        print("No walk registry at", args.walk)
        return

    groups: dict[tuple, list[dict]] = {}
    for r in rows:
        key = (
            int(float(r["L"])),
            float(r["kappa"]),
            r.get("tag_mode", "class3"),
            r["wait_mu"],
            r["wait_sig"],
        )
        groups.setdefault(key, []).append(r)

    summary_rows = []
    for (L, kappa, tag_mode, wmu, wsig), grp in sorted(groups.items()):
        by_class_p: dict[int, dict[float, list]] = {0: {}, 1: {}, 2: {}}
        for r in grp:
            mat = args.msd_dir / r["mat_file"]
            if not mat.exists():
                continue
            t, sum_r2, sum_r4, count = mat_moments(mat)
            p = float(r["p"])
            rep = int(float(r["replica"]))
            for c in range(3):
                msd = mean_msd(sum_r2, count, c)
                by_class_p[c].setdefault(p, []).append((rep, t, msd))

        for c, name in enumerate(CLASS_NAMES):
            p_vals = sorted(by_class_p[c].keys())
            if not p_vals:
                continue
            replica_drifts: list[tuple[float, float]] = []
            fan_t = None
            fan_alpha = []
            for p in p_vals:
                rep_curves = []
                drifts = []
                for rep, t, msd in by_class_p[c][p]:
                    tc, al = alpha_local(t, msd)
                    if tc.size:
                        if fan_t is None:
                            fan_t = tc
                        rep_curves.append(al)
                        lt = np.log(tc[tc > 0])
                        al2 = al[tc > 0]
                        drifts.append(alpha_drift(lt, al2))
                if drifts:
                    replica_drifts.append((p, float(np.nanmean(drifts))))
                if rep_curves and fan_t is not None:
                    stack = np.vstack(rep_curves)
                    fan_alpha.append((p, fan_t, np.nanmean(stack, axis=0)))

            if not replica_drifts:
                continue
            ps = np.array([x[0] for x in replica_drifts])
            dr = np.array([x[1] for x in replica_drifts])
            p_star_rep = []
            order = np.argsort(ps)
            ps_s = ps[order]
            dr_s = dr[order]
            for _ in range(200):
                noise = dr_s + np.random.default_rng(42).normal(0, np.nanstd(dr_s) * 0.15, dr_s.shape)
                p_star_rep.append(cross_zero(ps_s, noise))
            p_star_med, p_lo, p_hi = bootstrap_median(np.array(p_star_rep), seed=int(L + c))

            alpha_at_star = float("nan")
            alpha_ref = float("nan")
            if np.isfinite(p_star_med):
                for p in p_vals:
                    if abs(p - p_star_med) < 1e-6:
                        _, t, msd = by_class_p[c][p][0]
                        _, al = alpha_local(t, msd)
                        alpha_at_star = float(np.nanmedian(al))
                for p in p_vals:
                    if abs(p - args.p_ref) < 0.002:
                        _, t, msd = by_class_p[c][p][0]
                        _, al = alpha_local(t, msd)
                        alpha_ref = float(np.nanmedian(al[-max(3, len(al) // 5) :]))

            if fan_t is not None and fan_alpha:
                fig, ax = plt.subplots(figsize=(7, 5))
                for p, tc, al in fan_alpha:
                    ax.plot(tc, al, alpha=0.45, label=f"p={p:.3f}")
                ax.set_xscale("log")
                ax.set_xlabel("t")
                ax.set_ylabel(r"$\alpha(t)$")
                ax.set_title(f"L={L} k={kappa} class={name} wait=({wmu},{wsig})")
                ax.legend(fontsize=7, ncol=2)
                fig.tight_layout()
                fig.savefig(args.out / f"alpha_fan_L{L}_k{int(1000*kappa)}_{name}.png", dpi=140)
                plt.close(fig)

            summary_rows.append(
                dict(
                    L=L,
                    kappa=kappa,
                    class_name=name,
                    wait_mu=wmu,
                    wait_sig=wsig,
                    p_star=p_star_med,
                    p_star_ci_lo=p_lo,
                    p_star_ci_hi=p_hi,
                    alpha_at_p_star=alpha_at_star,
                    alpha_at_p_ref=args.p_ref,
                    alpha_ref_late=alpha_ref,
                )
            )

    out_csv = args.out / "separatrix_summary.csv"
    if summary_rows:
        cols = list(summary_rows[0].keys())
        with out_csv.open("w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=cols)
            w.writeheader()
            w.writerows(summary_rows)
    print("Wrote", out_csv)


if __name__ == "__main__":
    main()