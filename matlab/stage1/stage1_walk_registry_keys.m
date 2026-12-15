function keys = stage1_walk_registry_keys(filepath)
keys = containers.Map('KeyType', 'char', 'ValueType', 'logical');
if nargin < 1 || isempty(filepath) || ~exist(filepath, 'file')
    return;
end
fid = fopen(filepath, 'r');
hdr = strtrim(fgetl(fid));
cols = strsplit(hdr, ',');
col = @(n) find(strcmp(cols, n), 1);
line = fgetl(fid);
while ischar(line)
    parts = strsplit(line, ',');
    if numel(parts) < numel(cols)
        line = fgetl(fid);
        continue;
    end
    if isempty(col('NW'))
        k = stage1_walk_registry_row_key(str2double(parts{col('L')}), ...
            str2double(parts{col('kappa')}), str2double(parts{col('replica')}), ...
            str2double(parts{col('p')}));
    else
        wmu = str2double(parts{col('wait_mu')});
        wsg = str2double(parts{col('wait_sig')});
        k = stage1_walk_registry_row_key(str2double(parts{col('L')}), ...
            str2double(parts{col('kappa')}), str2double(parts{col('replica')}), ...
            str2double(parts{col('p')}), str2double(parts{col('NW')}), ...
            str2double(parts{col('T_sim')}), [wmu, wsg], ...
            str2double(parts{col('n_tsample')}), char(parts{col('tag_mode')}));
    end
    keys(k) = true;
    line = fgetl(fid);
end
fclose(fid);
end