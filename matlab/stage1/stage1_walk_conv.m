function stage1_walk_conv(varargin)
%STAGE1_WALK_CONV  Walk gel-point convergence from lattice_registry rows.
%
%   stage1_walk_conv('test'|'quick'|'full', 'n_workers', N, ...)

setup_stage1_path();

defaults = struct('mode', 'full', 'L', 100, 'kappa_list', [0, 0.6, 0.95, 1], ...
    'replicas', 1:8, 'NW', 2000, 'LW_list', [1e4, 4e4, 1.6e5, 6.4e5], ...
    'WAIT', [20, 5], 'p_void_min', 0.02, 'p_cap', 0.995, ...
    'lattice_registry', '', 'walk_registry', '', 'msd_dir', '', ...
    'n_workers', 0, 'use_p_grid', true);

args = varargin;
if ~isempty(args) && (ischar(args{1}) || isstring(args{1})) && isempty(strfind(char(args{1}), '='))
    defaults.mode = lower(char(args{1}));
    args(1) = [];
end
opts = stage1_parse_nv(args, defaults);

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

switch opts.mode
    case 'test'
        opts.L = 20;
        opts.kappa_list = 0.6;
        opts.replicas = 1;
        opts.NW = 24;
        opts.LW_list = [400, 800];
        opts.T_sim = round(max(opts.LW_list) / 10);
    case 'quick'
        opts.L = min(opts.L, 40);
        opts.replicas = min(opts.replicas, 2);
        opts.NW = min(opts.NW, 120);
        opts.LW_list = [2000, 8000];
        opts.T_sim = round(max(opts.LW_list) / 10);
    otherwise
        opts.T_sim = round(max(opts.LW_list) / 10);
end

opts.do_assert = strcmp(opts.mode, 'test');
opts.git_commit = stage1_git_head();
walk_cols = stage1_walk_registry_columns(opts.LW_list);
done = stage1_walk_registry_keys(opts.walk_registry);

lat_rows = stage1_registry_read_rows(opts.lattice_registry);
tasks = struct('lat_row', {}, 'p', {}, 'p_index', {}, 'pc_geom', {});
for i = 1:numel(lat_rows)
    r = lat_rows(i);
    if r.L ~= opts.L
        continue;
    end
    if ~any(abs(r.kappa - opts.kappa_list(:)) < 1e-9)
        continue;
    end
    if ~ismember(r.replica, opts.replicas)
        continue;
    end
    pc = stage1_registry_mean_void_pc(opts.lattice_registry, opts.L, r.kappa);
    if isnan(pc) && isfield(r, 'p_void_wrap')
        pc = r.p_void_wrap;
    end
    if isnan(pc)
        continue;
    end
    if opts.use_p_grid
        p_list = stage1_walk_p_grid(pc, 'p_cap', opts.p_cap, 'p_void_min', opts.p_void_min);
    else
        p_list = pc;
    end
    for pj = 1:numel(p_list)
        p = p_list(pj);
        key = stage1_walk_registry_row_key(r.L, r.kappa, r.replica, p);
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

if ~isempty(tasks)
    Ls = arrayfun(@(x) x.lat_row.L, tasks);
    [~, ord] = sort(Ls, 'descend');
    tasks = tasks(ord);
end

n_tasks = numel(tasks);
stage1_log_flush('=== stage1_walk_conv(%s): %d tasks L=%d', opts.mode, n_tasks, opts.L);
if n_tasks == 0
    return;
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
            if ~isempty(result.row)
                stage1_walk_registry_append_one(opts.walk_registry, result.row, walk_cols);
            end
            tr = tasks(ti);
            stage1_log_flush(['walk %d/%d L=%d k=%.3g rep=%d p=%.4f walk %.1fs ' ...
                'tot %.1fs el %.1fs'], k_done, n_tasks, tr.lat_row.L, tr.lat_row.kappa, ...
                tr.lat_row.replica, tr.p, result.walk_s, result.total_s, toc(t_run));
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
        if ~isempty(result.row)
            stage1_walk_registry_append_one(opts.walk_registry, result.row, walk_cols);
        end
        r = tasks(ti);
        stage1_log_flush('walk %d/%d L=%d k=%.3g rep=%d p=%.4f walk %.1fs el %.1fs', ...
            k_done, n_tasks, r.lat_row.L, r.lat_row.kappa, r.lat_row.replica, r.p, ...
            result.walk_s, toc(t_run));
    end
end
stage1_log_flush('walk_conv done %d tasks %.1fs', k_done, toc(t_run));
end