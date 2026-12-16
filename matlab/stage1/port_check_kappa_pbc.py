#!/usr/bin/env python3
"""Port-check for Stage 1 kappa_lattice_pbc (mirrors MATLAB logic)."""
import sys
from pathlib import Path

import numpy as np



def frontier6_pbc(occ):
    nbr = np.zeros_like(occ)
    for ax in range(3):
        nbr |= np.roll(occ, 1, ax) | np.roll(occ, -1, ax)
    return np.flatnonzero(nbr & ~occ)


def build_pkg(L, kappa, seed, p_max=0.96):
    rng = np.random.default_rng(seed)
    L3 = L**3
    target_max = max(1, min(L3, round(p_max * L3)))
    kappa = max(0.0, min(1.0, kappa))
    if kappa <= 0:
        return rng.permutation(L3)[:target_max]
    occ = np.zeros((L, L, L), bool)
    order = []
    while len(order) < target_max:
        if len(order) == 0:
            lin = int(rng.integers(L3))
        elif rng.random() < (1 - kappa):
            void = np.flatnonzero(~occ.ravel())
            lin = int(void[rng.integers(void.size)])
        else:
            fr = frontier6_pbc(occ)
            if fr.size == 0:
                void = np.flatnonzero(~occ.ravel())
                lin = int(void[rng.integers(void.size)])
            else:
                lin = int(fr[rng.integers(fr.size)])
        occ.ravel()[lin] = True
        order.append(lin)
    return np.array(order, np.int32)


def lattice_at(idx, p, L):
    n = max(0, min(L**3, round(p * L**3)))
    lat = np.zeros((L, L, L), bool)
    lat.ravel()[idx[:n]] = True
    return lat


def main():
    L, seed = 30, 42
    for kappa in [0, 0.6, 1.0]:
        idx = build_pkg(L, kappa, seed)
        lat = lattice_at(idx, 0.5, L)
        assert lat.shape == (L, L, L)
        assert abs(lat.mean() - 0.5) < 0.06

    idx = build_pkg(40, 0.99, 7, 0.95)
    n_max = round(0.95 * 40**3)
    assert len(idx) == n_max
  # prefix consistency: lattice at p only depends on round(p*L^3)
    for p in [0.6, 0.72, 0.88]:
        n = round(p * 40**3)
        lat1 = lattice_at(idx, p, 40)
        lat2 = np.zeros((40, 40, 40), bool)
        lat2.ravel()[idx[:n]] = True
        assert np.array_equal(lat1, lat2)
    print("port_check_kappa_pbc: OK")


if __name__ == "__main__":
    main()