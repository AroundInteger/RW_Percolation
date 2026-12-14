function stage1_geom_fss(varargin)
%STAGE1_GEOM_FSS  Build / resume geometric FSS lattice registry (parfor).
%
%   stage1_geom_fss()               — modest defaults
%   stage1_geom_fss('quick')        — small smoke
%   stage1_geom_fss('Name', value)  — L_list, kappa_list, n_replica, p_max,
%                                     registry_path, mat_dir, SaveAddIdx
%
%   Registry: output/lattice_registry.csv

setup_stage1_path();

defaults = struct('mode', '', 'L_list', [], 'kappa_list', [], 'n_replica', [], ...
    'p_max', 0.995, 'registry_path', '', 'mat_dir', '', 'SaveAddIdx', false);

args = varargin;
if ~isempty(args) && ischar(args{1}) && isempty(strfind(args{1}, '='))
    defaults.mode = lower(args{1});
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

fprintf('=== stage1_geom_fss: %d tasks (registry has %d keys)\n', numel(tasks), done_keys.Count);
if isempty(tasks)
    fprintf('Nothing to do.\n');
    return;
end

n_tasks = numel(tasks);
new_rows = cell(n_tasks, 1);
use_par = stage1_use_parfor();

if use_par && n_tasks > 1
    parfor ti = 1:n_tasks
        new_rows{ti} = build_one(tasks(ti), p_max, git_commit, save_pkg, mat_dir);
    end
else
    for ti = 1:n_tasks
        new_rows{ti} = build_one(tasks(ti), p_max, git_commit, save_pkg, mat_dir);
        fprintf('  built L=%d kappa=%g replica=%d\n', tasks(ti).L, tasks(ti).kappa, tasks(ti).replica);
    end
end

stage1_registry_append(registry_path, [new_rows{:}]);
fprintf('Appended %d rows -> %s\n', n_tasks, registry_path);
end

function row = build_one(task, p_max, git_commit, save_pkg, mat_dir)
row = stage1_registry_build_row(task.L, task.kappa, task.replica, ...
    'p_max', p_max, 'git_commit', git_commit, 'save_pkg', save_pkg, 'mat_dir', mat_dir);
end