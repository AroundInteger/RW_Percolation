function row = stage1_registry_build_row(L, kappa, replica, varargin)
%STAGE1_REGISTRY_BUILD_ROW  One registry row: build lattice + thresholds.
defs = struct('p_max', 0.995, 'git_commit', stage1_git_head(), 'save_pkg', false, 'mat_dir', '');
opts = stage1_parse_nv(varargin, defs);

seed = stage1_lattice_seed(L, replica);
[stream, rng_type] = stage1_rand_stream(seed);
pkg = kappa_lattice_pbc(L, kappa, seed, opts.p_max, stream);

row = struct();
row.L = L;
row.kappa = kappa;
row.replica = replica;
row.seed = seed;
row.rng_type = rng_type;
row.git_commit = opts.git_commit;
row.p_max = opts.p_max;
row.p_cap = pkg.p_cap;
row.n_built = pkg_sites_built(pkg);
row.add_idx_hash = stage1_add_idx_checksum(pkg);

thr = stage1_registry_thresholds(pkg);
fn = fieldnames(thr);
for i = 1:numel(fn)
    row.(fn{i}) = thr.(fn{i});
end

if opts.save_pkg && ~isempty(opts.mat_dir)
    if ~exist(opts.mat_dir, 'dir')
        mkdir(opts.mat_dir);
    end
    fname = stage1_registry_mat_name(L, kappa, replica);
    fpath = fullfile(opts.mat_dir, fname);
    save(fpath, 'pkg', '-v7');
    row.pkg_mat = fname;
else
    row.pkg_mat = '';
end

normed = stage1_registry_normalize_rows(row, stage1_registry_columns());
row = normed(1);
end