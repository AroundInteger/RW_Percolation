function w = wrap_at_n(pkg, n, phase, topo)
%WRAP_AT_N  Torus-wrap bit for occ or void after n growth steps.
if nargin < 4 || isempty(topo)
    topo = nbr6_pbc_build(pkg.L);
end
occ = lattice_occ_at_n(pkg, n);
if strcmp(phase, 'occ')
    w = torus_wraps_6(occ, topo);
else
    w = torus_wraps_6(~occ, topo);
end
end