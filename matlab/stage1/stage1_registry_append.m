function stage1_registry_append(filepath, new_rows)
%STAGE1_REGISTRY_APPEND  Append struct rows to registry CSV (stable column order).
if isempty(new_rows)
    return;
end
if ~isstruct(new_rows)
    error('new_rows must be a struct array');
end
[existing, ~] = stage1_registry_read(filepath);
all_rows = [existing(:); new_rows(:)]; %#ok<AGROW>
cols = stage1_registry_columns();
S = order_rows(all_rows, cols);
if exist(filepath, 'file') && isempty(existing)
    delete(filepath);
end
stage1_write_table(S, filepath);
end

function S = order_rows(rows, cols)
n = numel(rows);
S = repmat(struct(), n, 1);
for i = 1:n
    for c = 1:numel(cols)
        name = cols{c};
        if isfield(rows(i), name)
            S(i).(name) = rows(i).(name);
        else
            S(i).(name) = missing_default(name);
        end
    end
end
end

function d = missing_default(name)
if (length(name) >= 2 && name(1) == 'n' && name(2) == '_') || ...
        (length(name) >= 2 && name(1) == 'p' && name(2) == '_') || ...
        strcmp(name, 'add_idx_hash')
    d = NaN;
elseif strcmp(name, 'pkg_mat')
    d = '';
elseif strcmp(name, 'rng_type') || strcmp(name, 'git_commit')
    d = '';
else
    d = NaN;
end
end