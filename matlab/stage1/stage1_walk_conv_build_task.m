function result = stage1_walk_conv_build_task(task, opts)
result = struct('row', [], 'walk_s', NaN, 'total_s', NaN, 'skipped', false);
t0 = tic;

wait = opts.wait(:)';
meta = struct('L', task.lat_row.L, 'kappa', task.lat_row.kappa, ...
    'replica', task.lat_row.replica, 'p', task.p, 'NW', opts.NW, ...
    'T_sim', opts.T_sim, 'wait', wait, 'n_tsample', opts.n_tsample);
mat_path = stage1_walk_out_path(opts.msd_dir, meta);
if stage1_walk_output_ok(mat_path)
    result.row = stage1_walk_registry_row_from_mat(task, opts, mat_path);
    result.skipped = true;
    result.total_s = toc(t0);
    return;
end

pkg = stage1_lattice_cache_load(opts.lattice_cache_dir, task.lat_row, 'verify_hash', true);
L = pkg.L;
occ = kappa_lattice_at_p(pkg, task.p);
clear pkg;
void = ~occ;
void_frac = nnz(void) / numel(void);
if void_frac < opts.p_void_min
    result.total_s = toc(t0);
    return;
end

topo = nbr6_pbc_build(L);
vc = stage1_void_cluster_info(void, topo);
P_inf = vc.P_inf;
clear topo;
stream = stage1_walk_stream(task.lat_row.seed, task.p_index);
t_samples = stage1_log_sample_times(opts.T_sim, opts.n_tsample);

free_idx = find(void);
nw = min(opts.NW, numel(free_idx));
if nw < 2
    result.total_s = toc(t0);
    return;
end
if isempty(stream)
    rp = free_idx(randperm(numel(free_idx), nw));
else
    perm = stage1_rand_perm(stream, numel(free_idx));
    rp = free_idx(perm(1:nw));
end
wrap_sites = vc.site_on_wrapping_cluster(:);
tags = wrap_sites(rp);
clear vc void free_idx wrap_sites;

tw = tic;
wout = stage1_walk_simulate(occ, opts.T_sim, L, opts.NW, wait, stream, ...
    'do_assert', opts.do_assert, 't_samples', t_samples, 'tags', tags);
result.walk_s = toc(tw);
clear occ;
if ~wout.ok
    result.total_s = toc(t0);
    return;
end

sum_r2 = wout.sum_r2;
sum_r4 = wout.sum_r4;
count = wout.count;
t_samples = wout.t_samples;
clear wout;

out = struct('t_samples', t_samples, 'sum_r2', sum_r2, 'sum_r4', sum_r4, ...
    'count', count, 'wait', wait, 'P_inf', P_inf, 'void_frac', void_frac, 'tags', tags);
stage1_atomic_save_mat(mat_path, out);

[~, nf, e] = fileparts(mat_path);
row = struct();
row.L = L;
row.kappa = task.lat_row.kappa;
row.replica = task.lat_row.replica;
row.p = task.p;
row.NW = opts.NW;
row.T_sim = opts.T_sim;
row.wait_mu = wait(1);
row.wait_sig = wait(min(2, numel(wait)));
row.n_tsample = opts.n_tsample;
row.tag_mode = opts.tag_mode;
row.seed = task.lat_row.seed;
row.git_commit = opts.git_commit;
row.pc_geom_void = task.pc_geom;
row.void_frac = void_frac;
row.P_inf = P_inf;
row.nw_all = nw;
row.nw_wrap = sum(tags);
row.nw_fin = nw - row.nw_wrap;
row.mat_file = [nf, e];

result.row = row;
result.total_s = toc(t0);
fprintf('[walk-worker] L=%d k=%.3g rep=%d p=%.4f walk %.1fs\n', ...
    L, row.kappa, row.replica, row.p, result.walk_s);
end