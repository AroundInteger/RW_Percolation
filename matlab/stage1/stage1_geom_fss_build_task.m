function result = stage1_geom_fss_build_task(task, p_max, git_commit, save_pkg, mat_dir)
%STAGE1_GEOM_FSS_BUILD_TASK  One lattice + thresholds (worker-safe, timed).

result = struct('row', [], 'build_s', NaN, 'thr_s', NaN, 'total_s', NaN);
t0 = tic;

opts = struct('p_max', p_max, 'git_commit', git_commit, 'save_pkg', save_pkg, 'mat_dir', mat_dir);
seed = stage1_lattice_seed(task.L, task.replica);
[stream, rng_type] = stage1_rand_stream(seed);

tb = tic;
pkg = kappa_lattice_pbc(task.L, task.kappa, seed, opts.p_max, stream);
pkg.rng_type = rng_type;
result.build_s = toc(tb);

tt = tic;
thr = stage1_registry_thresholds(pkg);
result.thr_s = toc(tt);

row = stage1_registry_row_from_parts(task.L, task.kappa, task.replica, pkg, thr, opts);
clear pkg thr stream;

result.total_s = toc(t0);
result.row = row;

stage1_log_flush('[worker] L=%d kappa=%.4g rep=%d build %.1fs thr %.1fs', ...
    task.L, task.kappa, task.replica, result.build_s, result.thr_s);
end