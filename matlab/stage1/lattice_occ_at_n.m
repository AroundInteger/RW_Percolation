function occ = lattice_occ_at_n(pkg, n)
%LATTICE_OCC_AT_N  Occupied lattice after the first n sites in add_idx order.
L = pkg.L;
n = max(0, min(pkg_sites_built(pkg), n));
occ = false(L, L, L);
if n > 0
    occ(pkg.add_idx(1:n)) = true;
end
end