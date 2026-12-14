function m = percolation_metrics_at_p(pkg, p)
%PERCOLATION_METRICS_AT_P  Spanning metrics for occupied and void phases at density p.
occ = kappa_lattice_at_p(pkg, p);
void = ~occ;
m.p = p;
m.p_occ = nnz(occ) / pkg.L3;
m.occ_wrap = torus_wraps_6(occ);
m.void_wrap = torus_wraps_6(void);
m.occ_span_z = span_face_open_6(occ, 3);
m.void_span_z = span_face_open_6(void, 3);
m.occ_span_any = span_face_open_6(occ, 1) || span_face_open_6(occ, 2) || span_face_open_6(occ, 3);
m.void_span_any = span_face_open_6(void, 1) || span_face_open_6(void, 2) || span_face_open_6(void, 3);