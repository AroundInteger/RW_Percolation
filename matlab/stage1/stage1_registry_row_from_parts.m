function row = stage1_registry_row_from_parts(L, kappa, replica, pkg, thr, opts)
row = struct();
row.L = L;
row.kappa = kappa;
row.replica = replica;
row.seed = stage1_lattice_seed(L, replica);
row.rng_type = pkg.rng_type;
row.git_commit = opts.git_commit;
row.p_max = opts.p_max;
row.p_cap = pkg.p_cap;
row.n_built = pkg_sites_built(pkg);
row.add_idx_hash = stage1_add_idx_checksum_str(stage1_add_idx_checksum(pkg));
row.add_idx_hash_v2 = stage1_add_idx_hash_v2_hex(pkg);
fn = fieldnames(thr);
for i = 1:numel(fn)
    row.(fn{i}) = thr.(fn{i});
end
if opts.save_pkg && ~isempty(opts.mat_dir)
    if ~exist(opts.mat_dir, 'dir')
        mkdir(opts.mat_dir);
    end
    fname = stage1_registry_mat_name(L, kappa, replica);
    save(fullfile(opts.mat_dir, fname), 'pkg', '-v7');
    row.pkg_mat = fname;
else
    row.pkg_mat = '';
end
normed = stage1_registry_normalize_rows(row, stage1_registry_columns());
row = normed(1);
end