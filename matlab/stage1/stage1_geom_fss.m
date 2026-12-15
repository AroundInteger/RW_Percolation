function stage1_geom_fss(varargin)
%STAGE1_GEOM_FSS  Build / resume geometric FSS lattice registry (incremental).
%
%   stage1_geom_fss('quick'|'test'|'full')
%   stage1_geom_fss('L_list', [50 100], 'n_workers', 6, ...)
%
%   Each finished task appends one row immediately (parfeval + fetchNext on
%   MATLAB; serial fallback on Octave). Tasks run largest L first.

setup_stage1_path();

defaults = struct('mode', '', 'L_list', [], 'kappa_list', [], 'n_replica', [], ...
    'p_max', 0.995, 'registry_path', '', 'mat_dir', '', 'SaveAddIdx', false, ...
    'n_workers', 0);

args = varargin;
if ~isempty(args) && (ischar(args{1}) || isstring(args{1})) && isempty(strfind(char(args{1}), '='))
    defaults.mode = lower(char(args{1}));
    args(1) = [];
end
opts = stage1_parse_nv(args, defaults);

here = fileparts(mfilename('fullpath'));
out_dir = fullfile(here, 'output');
if isempty(opts.registry_path)
    registry_path = fullfile(out_dir, 'lattice_registry.csv');
else
    registry_path = opts.registry_path;
end
if isempty(opts.mat_dir)
    mat_dir = fullfile(out_dir, 'registry_pkgs');
else
    mat_dir = opts.mat_dir;
end

switch opts.mode
    case 'quick'
        L_list = opts.L_list; if isempty(L_list), L_list = [24, 32]; end
        kappa_list = opts.kappa_list; if isempty(kappa_list), kappa_list = [0, 0.6]; end
        n_replica = opts.n_replica; if isempty(n_replica), n_replica = 2; end
    case 'test'
        L_list = [20];
        kappa_list = [0.6];
        n_replica = 1;
    case {'full', 'modest'}
        L_list = opts.L_list;
        if isempty(L_list)
            L_list = [50, 100, 200, 400];
        end
        kappa_list = opts.kappa_list;
        if isempty(kappa_list)
            kappa_list = [0, 0.6, 0.95, 1];
        end
        n_replica = opts.n_replica;
        if isempty(n_replica)
            n_replica = 8;
        end
    otherwise
        L_list = opts.L_list;
        if isempty(L_list)
            L_list = [50, 100, 200, 400];
        end
        kappa_list = opts.kappa_list;
        if isempty(kappa_list)
            kappa_list = [0, 0.6, 0.95, 1];
        end
        n_replica = opts.n_replica;
        if isempty(n_replica)
            n_replica = 8;
        end
end

p_max = opts.p_max;
save_pkg = opts.SaveAddIdx;
git_commit = stage1_git_head();
n_workers = opts.n_workers;

[~, done_keys] = stage1_registry_read(registry_path);
tasks = struct('L', {}, 'kappa', {}, 'replica', {});
for iL = 1:numel(L_list)
    L = L_list(iL);
    for rep = 1:n_replica
        for ik = 1:numel(kappa_list)
            kappa = kappa_list(ik);
            key = stage1_registry_row_key(L, kappa, rep);
            if isKey(done_keys, key)
                continue;
            end
            t.L = L;
            t.kappa = kappa;
            t.replica = rep;
            tasks(end + 1) = t; %#ok<AGROW>
        end
    end
end

if ~isempty(tasks)
    Ls = [tasks.L];
    [~, ord] = sort(Ls, 'descend');
    tasks = tasks(ord);
end

n_tasks = numel(tasks);
stage1_log_flush('=== stage1_geom_fss: %d tasks (registry has %d keys); largest L first', ...
    n_tasks, done_keys.Count);
if n_tasks == 0
    stage1_log_flush('Nothing to do.');
    return;
end

pool = stage1_geom_fss_pool(n_workers);
use_parfeval = ~isempty(pool) && (exist('parfeval', 'builtin') == 5 || exist('parfeval', 'file') == 2);

t_run = tic;
k_done = 0;

if use_parfeval
    nw = min(pool.NumWorkers, n_tasks);
    futures = parallel.FevalFuture.empty(1, nw);
    task_i = 1;
    try
        for w = 1:nw
            futures(w) = parfeval(pool, @stage1_geom_fss_build_task, 1, tasks(task_i), ...
                p_max, git_commit, save_pkg, mat_dir);
            task_i = task_i + 1;
        end
        while k_done < n_tasks
            [slot, result] = fetchNext(futures);
            k_done = k_done + 1;
            stage1_registry_append_one(registry_path, result.row);
            r = result.row;
            stage1_log_flush(['done %d/%d L=%d kappa=%.4g rep=%d build %.1fs thr %.1fs ' ...
                'total %.1fs elapsed %.1fs'], k_done, n_tasks, r.L, r.kappa, r.replica, ...
                result.build_s, result.thr_s, result.total_s, toc(t_run));
            if task_i <= n_tasks
                futures(slot) = parfeval(pool, @stage1_geom_fss_build_task, 1, tasks(task_i), ...
                    p_max, git_commit, save_pkg, mat_dir);
                task_i = task_i + 1;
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
        result = stage1_geom_fss_build_task(tasks(ti), p_max, git_commit, save_pkg, mat_dir);
        k_done = k_done + 1;
        stage1_registry_append_one(registry_path, result.row);
        r = result.row;
        stage1_log_flush(['done %d/%d L=%d kappa=%.4g rep=%d build %.1fs thr %.1fs ' ...
            'total %.1fs elapsed %.1fs'], k_done, n_tasks, r.L, r.kappa, r.replica, ...
            result.build_s, result.thr_s, result.total_s, toc(t_run));
    end
end

stage1_log_flush('Finished %d tasks in %.1fs -> %s', k_done, toc(t_run), registry_path);
end