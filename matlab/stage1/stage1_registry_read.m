function [rows, keys] = stage1_registry_read(filepath)
%STAGE1_REGISTRY_READ  Load registry CSV to struct array (empty if missing).
rows = struct([]);
keys = containers.Map('KeyType', 'char', 'ValueType', 'logical');
if nargin < 1 || isempty(filepath) || ~exist(filepath, 'file')
    return;
end

if exist('readtable', 'file') == 2
    try
        imp = detectImportOptions(filepath);
        want = intersect(imp.VariableNames, {'add_idx_hash', 'add_idx_hash_v2'});
        if ~isempty(want)
            imp = setvartype(imp, want, 'char');
        end
        T = readtable(filepath, imp);
    catch
        T = readtable(filepath, 'VariableNamingRule', 'preserve');
    end
    if height(T) == 0
        return;
    end
    rows = table2struct(T);
    if ~isstruct(rows)
        rows = rows';
    end
    rows = stage1_registry_coerce_hash_fields(rows);
    for i = 1:numel(rows)
        k = stage1_registry_row_key(rows(i).L, rows(i).kappa, rows(i).replica);
        keys(k) = true;
    end
    return;
end

fid = fopen(filepath, 'r');
hdr = strtrim(fgetl(fid));
cols = strsplit(hdr, ',');
line = fgetl(fid);
raw_rows = {};
while ischar(line)
    raw_rows{end + 1} = line; %#ok<AGROW>
    line = fgetl(fid);
end
fclose(fid);

n = numel(raw_rows);
if n == 0
    return;
end
rows = repmat(struct(), n, 1);
for i = 1:n
    parts = strsplit(raw_rows{i}, ',');
    for j = 1:min(numel(parts), numel(cols))
        name = cols{j};
        raw = strtrim(parts{j});
        if strcmp(name, 'add_idx_hash') || strcmp(name, 'add_idx_hash_v2')
            rows(i).(name) = raw;
        else
            num = str2double(raw);
            if ~isnan(num) && ~isempty(raw)
                rows(i).(name) = num;
            else
                rows(i).(name) = raw;
            end
        end
    end
    k = stage1_registry_row_key(rows(i).L, rows(i).kappa, rows(i).replica);
    keys(k) = true;
end
rows = stage1_registry_coerce_hash_fields(rows);
end