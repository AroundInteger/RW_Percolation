function lattice = kappa_lattice_at_p(pkg, p)
%KAPPA_LATTICE_AT_P  Logical occupied lattice at target occupation probability p.
L = pkg.L;
n_sites = max(0, min(pkg.L3, round(p * pkg.L3)));
n_built = pkg_sites_built(pkg);
if n_sites > n_built
    error('kappa_lattice_at_p:InsufficientPmax', ...
        'Requested p=%.6f (%d sites) exceeds pkg (%d sites, p_max %.6f).', ...
        p, n_sites, n_built, n_built / pkg.L3);
end
lattice = lattice_occ_at_n(pkg, n_sites);