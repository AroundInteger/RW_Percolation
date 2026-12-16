function stage1_walk_conv(varargin)
%STAGE1_WALK_CONV  Cluster-tagged walks from lattice_registry rows.
setup_stage1_path();

defaults = struct('mode', 'full', 'L', 100, 'L_list', [], 'kappa_list', [0, 0.6, 0.95, 1], ...
    'replicas', 1:8, 'NW', 2000, 'LW_list', [1e4, 4e4, 1.6e5, 6.4e5], 'T_sim', [], ...
    'wait', [20, 5], 'WAIT', [], 'n_tsample', 150, 'p_list', [], ...
    'p_window', 0.06, 'p_step', 0.005, 'p_anchor_offsets', [], ...
    'p_void_min', 0.02, 'p_cap', 0.995, 'lattice_registry', '', 'walk_registry', '', ...
    'msd_dir', '', 'n_workers', 0, 'tag_mode', 'class3', 'lattice_cache_dir', '', ...
    'max_mem_gb', [], 'prebuild_lattice_cache', true);

args = varargin;
known_modes = {'full', 'quick', 'test'};
if ~isempty(args) && (ischar(args{1}) || isstring(args{1}))
    a1 = lower(char(args{1}));
    if isempty(strfind(a1, '=')) && any(strcmp(a1, known_modes))
        defaults.mode = a1;
        args(1) = [];
    end
end
opts = stage1_parse_nv(args, defaults);
if ~isempty(opts.WAIT)
    opts.wait = opts.WAIT;
end

here = fileparts(mfilename('fullpath'));
out_dir = fullfile(here, 'output');
if isempty(opts.lattice_registry)
    opts.lattice_registry = fullfile(out_dir, 'lattice_registry.csv');
end
if isempty(opts.walk_registry)
    opts.walk_registry = fullfile(out_dir, 'walk_registry.csv');
end
if isempty(opts.msd_dir)
    opts.msd_dir = fullfile(out_dir, 'walk_msd');
end
if ~exist(opts.msd_dir, 'dir')
    mkdir(opts.msd_dir);
end
if isempty(opts.lattice_cache_dir)
    opts.lattice_cache_dir = fullfile(out_dir, 'lattice_cache');
end
if ~isempty(opts.max_mem_gb) && opts.n_workers > 0
    est_per_worker_gb = 3.2;
    need = opts.n_workers * est_per_worker_gb;
    if need > opts.max_mem_gb
        warning('stage1:walkMem', ...
            ['Requested %d workers (~%.1f GB/worker at L=200) exceed max_mem_gb=%.1f; ' ...
            'reduce n_workers or raise swap risk.'], opts.n_workers, est_per_worker_gb, opts.max_mem_gb);
    end
end

if isempty(opts.L_list)
    opts.L_list = opts.L;
end
opts.L_list = opts.L_list(:)';

switch opts.mode
    case 'test'
        opts.L_list = 20;
        opts.kappa_list = 0.6;
        opts.replicas = 1;
        opts.NW = 24;
        opts.T_sim = 800;
        opts.n_tsample = 40;
        opts.p_window = 0.06;
        opts.p_step = 0.02;
    case 'quick'
        opts.replicas = min(opts.replicas, 2);
        opts.NW = min(opts.NW, 120);
        if isempty(opts.T_sim)
            opts.T_sim = 8000;
        end
        opts.n_tsample = min(opts.n_tsample, 60);
        opts.p_window = min(opts.p_window, 0.04);
        opts.p_step = max(opts.p_step, 0.01);
    otherwise
        if isempty(opts.T_sim)
            opts.T_sim = round(max(opts.LW_list) / 10);
        end
end

opts.do_assert = strcmp(opts.mode, 'test');
opts.git_commit = stage1_git_head();
walk_cols = stage1_walk_registry_columns();
done = stage1_walk_registry_keys(opts.walk_registry);

lat_rows = stage1_registry_read_rows(opts.lattice_registry);
tasks = struct('lat_row', {}, 'p', {}, 'p_index', {}, 'pc_geom', {});
for iL = 1:numel(opts.L_list)
    Ltar = opts.L_list(iL);
    for i = 1:numel(lat_rows)
        r = lat_rows(i);
        if r.L ~= Ltar
            continue;
        end
        if ~any(abs(r.kappa - opts.kappa_list(:)) < 1e-9)
            continue;
        end
        if ~ismember(r.replica, opts.replicas)
            continue;
        end
        pc = stage1_registry_mean_void_pc(opts.lattice_registry, Ltar, r.kappa);
        if isnan(pc) && isfield(r, 'p_void_wrap')
            pc = r.p_void_wrap;
        end
        if isnan(pc)
            continue;
        end
        popts = struct('p_list', opts.p_list, 'p_cap', opts.p_cap, ...
            'p_void_min', opts.p_void_min, 'p_window', opts.p_window, ...
            'p_step', opts.p_step, 'p_anchor_offsets', opts.p_anchor_offsets);
        p_list = stage1_walk_p_list(pc, popts);
        for pj = 1:numel(p_list)
            p = p_list(pj);
            key = stage1_walk_registry_row_key(r.L, r.kappa, r.replica, p, opts.NW, ...
                opts.T_sim, opts.wait, opts.n_tsample, opts.tag_mode);
            wait = opts.wait(:)';
            meta = struct('L', r.L, 'kappa', r.kappa, 'replica', r.replica, 'p', p, ...
                'NW', opts.NW, 'T_sim', opts.T_sim, 'wait', wait, 'n_tsample', opts.n_tsample);
            mat_path = stage1_walk_out_path(opts.msd_dir, meta);
            if stage1_walk_output_ok(mat_path)
                if ~isKey(done, key)
                    tsk.lat_row = r;
                    tsk.p = p;
                    tsk.p_index = pj;
                    tsk.pc_geom = pc;
                    row = stage1_walk_registry_row_from_mat(tsk, opts, mat_path);
                    stage1_walk_registry_append_one(opts.walk_registry, row, walk_cols);
                    done(key) = true;
                end
                continue;
            end
            if isKey(done, key)
                continue;
            end
            t.lat_row = r;
            t.p = p;
            t.p_index = pj;
            t.pc_geom = pc;
            tasks(end + 1) = t; %#ok<AGROW>
        end
    end
end

if ~isempty(tasks)
    Ls = arrayfun(@(x) x.lat_row.L, tasks);
    [~, ord] = sort(Ls, 'descend');
    tasks = tasks(ord);
end

n_tasks = numel(tasks);
stage1_log_flush('=== stage1_walk_conv(%s): %d tasks', opts.mode, n_tasks);
if n_tasks == 0
    return;
end

if opts.prebuild_lattice_cache
    lat_rows = stage1_tasks_unique_lat_rows(tasks);
    [~, lat_rows] = stage1_lattice_cache_prebuild(opts.lattice_cache_dir, lat_rows, ...
        opts.lattice_registry);
    tasks = stage1_tasks_apply_lat_rows(tasks, lat_rows);
end

pool = stage1_geom_fss_pool(opts.n_workers);
use_pf = ~isempty(pool) && (exist('parfeval', 'builtin') == 5 || exist('parfeval', 'file') == 2);
t_run = tic;
k_done = 0;

if use_pf
    nw = min(pool.NumWorkers, n_tasks);
    futures = parallel.FevalFuture.empty(1, 0);
    task_ids = zeros(1, nw);
    qi = 1;
    try
        for w = 1:nw
            futures(w) = parfeval(pool, @stage1_walk_conv_build_task, 1, tasks(qi), opts);
            task_ids(w) = qi;
            qi = qi + 1;
        end
        while k_done < n_tasks
            [slot, result] = fetchNext(futures);
            ti = task_ids(slot);
            k_done = k_done + 1;
            done = stage1_walk_registry_commit(result, opts.walk_registry, walk_cols, done);
            tr = tasks(ti);
            stage1_log_flush(['walk %d/%d L=%d k=%.3g rep=%d p=%.4f walk %.1fs ' ...
                'el %.1fs'], k_done, n_tasks, tr.lat_row.L, tr.lat_row.kappa, ...
                tr.lat_row.replica, tr.p, result.walk_s, toc(t_run));
            if qi <= n_tasks
                futures(slot) = parfeval(pool, @stage1_walk_conv_build_task, 1, tasks(qi), opts);
                task_ids(slot) = qi;
                qi = qi + 1;
            end
        end
    catch ME
        if ~isempty(futures)
            cancel(futures);
        end
        rethrow(ME);
    end
else
    for ti = 1:n_tasks
        result = stage1_walk_conv_build_task(tasks(ti), opts);
        k_done = k_done + 1;
        done = stage1_walk_registry_commit(result, opts.walk_registry, walk_cols, done);
        tr = tasks(ti);
        stage1_log_flush('walk %d/%d L=%d k=%.3g rep=%d p=%.4f walk %.1fs el %.1fs', ...
            k_done, n_tasks, tr.lat_row.L, tr.lat_row.kappa, tr.lat_row.replica, tr.p, ...
            result.walk_s, toc(t_run));
    end
end
stage1_log_flush('walk_conv done %d tasks %.1fs', k_done, toc(t_run));
end