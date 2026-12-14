function lattice = kappa_lattice_at_p(pkg, p)
%KAPPA_LATTICE_AT_P  Logical occupied lattice at target occupation probability p.
L = pkg.L;
n_sites = max(0, min(pkg.L3, round(p * pkg.L3)));
lattice = false(L, L, L);
if n_sites == 0
    return;
end
lattice(pkg.add_idx(1:n_sites)) = true;