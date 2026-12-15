function d = stage1_registry_missing_default(name)
if (length(name) >= 2 && name(1) == 'n' && name(2) == '_') || ...
        (length(name) >= 2 && name(1) == 'p' && name(2) == '_') || ...
        strcmp(name, 'add_idx_hash')
    d = NaN;
elseif strcmp(name, 'pkg_mat') || strcmp(name, 'rng_type') || strcmp(name, 'git_commit')
    d = '';
else
    d = NaN;
end
end