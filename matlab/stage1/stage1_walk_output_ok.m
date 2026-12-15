function ok = stage1_walk_output_ok(mat_path)
%STAGE1_WALK_OUTPUT_OK  True if walk .mat exists and has required fields.
ok = false;
if nargin < 1 || isempty(mat_path) || ~exist(mat_path, 'file')
    return;
end
try
    info = whos('-file', mat_path);
    names = {info.name};
    need = {'t_samples', 'sum_r2', 'sum_r4', 'count'};
    for k = 1:numel(need)
        if ~any(strcmp(names, need{k}))
            return;
        end
    end
    S = load(mat_path, 'sum_r2', 'count');
    if isempty(S.sum_r2) || isempty(S.count) || any(S.count(:) < 1)
        return;
    end
    ok = true;
catch
    ok = false;
end
end