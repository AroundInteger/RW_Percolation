function S = stage1_registry_normalize_rows(rows, cols)
%STAGE1_REGISTRY_NORMALIZE_ROWS  Force canonical registry fields (0x0-safe).
if nargin < 2 || isempty(cols)
    cols = stage1_registry_columns();
end

if ~isstruct(rows)
    S = empty_registry_rows(cols);
    return;
end

n = numel(rows);
if n == 0
    S = empty_registry_rows(cols);
    return;
end

S = repmat(single_registry_defaults(cols), n, 1);
for i = 1:n
    for c = 1:numel(cols)
        name = cols{c};
        if isfield(rows(i), name)
            S(i).(name) = rows(i).(name);
        end
    end
end
end

function S = empty_registry_rows(cols)
S = repmat(single_registry_defaults(cols), 0, 1);
end

function r = single_registry_defaults(cols)
r = struct();
for k = 1:numel(cols)
    r.(cols{k}) = stage1_registry_missing_default(cols{k});
end
end