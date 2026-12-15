function stage1_registry_patch_v2(filepath, L, kappa, replica, v2hex)
%STAGE1_REGISTRY_PATCH_V2  Set add_idx_hash_v2 for one row (atomic rewrite).
if nargin < 5 || isempty(filepath) || ~exist(filepath, 'file')
    return;
end
[rows, ~] = stage1_registry_read(filepath);
if isempty(rows)
    return;
end
patched = false;
for i = 1:numel(rows)
    if rows(i).L == L && abs(rows(i).kappa - kappa) < 1e-9 && rows(i).replica == replica
        rows(i).add_idx_hash_v2 = char(v2hex);
        patched = true;
        break;
    end
end
if patched
    stage1_registry_atomic_rewrite(filepath, rows);
end
end