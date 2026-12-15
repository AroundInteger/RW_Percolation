function result = stage1_walk_conv_build_task(task, opts)
%STAGE1_WALK_CONV_BUILD_TASK  One (lattice, p) walk — worker entry.

result = struct('row', [], 'walk_s', NaN, 'total_s', NaN);
t0 = tic;

pkg = lattice_from_registry(task.lat_row, 'verify_hash', true);
L = pkg.L;
occ = kappa_lattice_at_p(pkg, task.p);
void_frac = 1 - nnz(occ) / numel(occ);
if void_frac < opts.p_void_min
    result.total_s = toc(t0);
    result.row = [];
    return;
end

stream = stage1_walk_stream(task.lat_row.seed, task.p_index);
tw = tic;
wout = stage1_walk_simulate(occ, opts.T_sim, L, opts.NW, opts.WAIT, stream, opts.do_assert);
result.walk_s = toc(tw);
if ~wout.ok
    result.total_s = toc(t0);
    return;
end

msd_path = stage1_walk_msd_path(opts.msd_dir, L, task.lat_row.kappa, ...
    task.lat_row.replica, task.p);
msd_t = (1:opts.T_sim)';
msd = wout.msd;
save(msd_path, 'msd_t', 'msd', '-v7');

row = struct();
row.L = L;
row.kappa = task.lat_row.kappa;
row.replica = task.lat_row.replica;
row.p = task.p;
row.seed = task.lat_row.seed;
row.git_commit = opts.git_commit;
row.pc_geom_void = task.pc_geom;
row.nfree_frac = wout.nfree_frac;
row.nw_used = wout.nw_used;
row.T_sim = opts.T_sim;
row.msd_mat = name_from_path(msd_path);

for lw = opts.LW_list(:)'
    [a, r2, ~, ~] = alpha_from_msd(wout.msd, lw);
    row.(sprintf('alpha_LW%d', lw)) = a;
    row.(sprintf('r2_LW%d', lw)) = r2;
end

result.row = row;
result.total_s = toc(t0);
fprintf('[walk-worker] L=%d k=%.3g rep=%d p=%.4f walk %.1fs\n', ...
    L, row.kappa, row.replica, row.p, result.walk_s);
end

function n = name_from_path(p)
[~, n, e] = fileparts(p);
n = [n, e];
end