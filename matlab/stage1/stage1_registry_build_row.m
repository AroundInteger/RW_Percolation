function row = stage1_registry_build_row(L, kappa, replica, varargin)
%STAGE1_REGISTRY_BUILD_ROW  One registry row: build lattice + thresholds.
defs = struct('p_max', 0.995, 'git_commit', stage1_git_head(), 'save_pkg', false, 'mat_dir', '');
opts = stage1_parse_nv(varargin, defs);

seed = stage1_lattice_seed(L, replica);
[stream, rng_type] = stage1_rand_stream(seed);
pkg = kappa_lattice_pbc(L, kappa, seed, opts.p_max, stream);
pkg.rng_type = rng_type;

thr = stage1_registry_thresholds(pkg);
row = stage1_registry_row_from_parts(L, kappa, replica, pkg, thr, opts);
clear pkg thr;
end