function m = percolation_metrics_at_p(pkg, p, occ, topo)
%PERCOLATION_METRICS_AT_P  Spanning metrics at density p (optional pre-built occ/topo).
if nargin < 3 || isempty(occ)
    occ = kappa_lattice_at_p(pkg, p);
end
if nargin < 4 || isempty(topo)
    topo = nbr6_pbc_build(pkg.L);
end
void = ~occ;
m.p = p;
m.p_occ = nnz(occ) / pkg.L3;
m.occ_wrap = torus_wraps_6(occ, topo);
m.void_wrap = torus_wraps_6(void, topo);
m.occ_span_z = span_face_open_6(occ, 3);
m.void_span_z = span_face_open_6(void, 3);
m.occ_span_any = span_face_open_6(occ, 1) || span_face_open_6(occ, 2) || span_face_open_6(occ, 3);
m.void_span_any = span_face_open_6(void, 1) || span_face_open_6(void, 2) || span_face_open_6(void, 3);
end