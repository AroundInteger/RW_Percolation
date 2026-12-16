function d = stage1_registry_missing_default(name)
if strcmp(name, 'add_idx_hash') || strcmp(name, 'add_idx_hash_v2') || strcmp(name, 'pkg_mat') || ...
        strcmp(name, 'rng_type') || strcmp(name, 'git_commit')
    d = '';
elseif (length(name) >= 2 && name(1) == 'n' && name(2) == '_') || ...
        (length(name) >= 2 && name(1) == 'p' && name(2) == '_')
    d = NaN;
else
    d = NaN;
end
end