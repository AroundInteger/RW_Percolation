function keys = stage1_walk_registry_keys(filepath)
keys = containers.Map('KeyType', 'char', 'ValueType', 'logical');
if nargin < 1 || isempty(filepath) || ~exist(filepath, 'file')
    return;
end
fid = fopen(filepath, 'r');
hdr = strtrim(fgetl(fid));
cols = strsplit(hdr, ',');
ii = find(strcmp(cols, 'L'), 1);
ik = find(strcmp(cols, 'kappa'), 1);
ir = find(strcmp(cols, 'replica'), 1);
ip = find(strcmp(cols, 'p'), 1);
line = fgetl(fid);
while ischar(line)
    parts = strsplit(line, ',');
    if numel(parts) >= max([ii, ik, ir, ip])
        L = str2double(parts{ii});
        kappa = str2double(parts{ik});
        rep = str2double(parts{ir});
        p = str2double(parts{ip});
        keys(stage1_walk_registry_row_key(L, kappa, rep, p)) = true;
    end
    line = fgetl(fid);
end
fclose(fid);
end