function row = stage1_walk_registry_row_from_mat(task, opts, mat_path)
%STAGE1_WALK_REGISTRY_ROW_FROM_MAT  Rebuild registry row from completed walk .mat.
[~, nf, e] = fileparts(mat_path);
S = load(mat_path, 'void_frac', 'P_inf', 'tags', 'wait');
L = task.lat_row.L;
wait = opts.wait(:)';
if isfield(S, 'wait') && ~isempty(S.wait)
    wait = S.wait(:)';
end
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
if isfield(S, 'void_frac')
    row.void_frac = S.void_frac;
else
    row.void_frac = NaN;
end
if isfield(S, 'P_inf')
    row.P_inf = S.P_inf;
else
    row.P_inf = NaN;
end
if isfield(S, 'tags')
    tags = logical(S.tags(:));
    nw = numel(tags);
    row.nw_all = nw;
    row.nw_wrap = sum(tags);
    row.nw_fin = nw - row.nw_wrap;
else
    row.nw_all = NaN;
    row.nw_wrap = NaN;
    row.nw_fin = NaN;
end
row.mat_file = [nf, e];
end