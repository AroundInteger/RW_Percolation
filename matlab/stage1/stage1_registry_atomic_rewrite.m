function stage1_registry_atomic_rewrite(filepath, rows)
%STAGE1_REGISTRY_ATOMIC_REWRITE  Rewrite registry CSV atomically.
cols = stage1_registry_columns();
rows = stage1_registry_normalize_rows(rows, cols);
[d, b, ~] = fileparts(filepath);
if isempty(d)
    d = pwd;
end
if ~exist(d, 'dir')
    mkdir(d);
end
part = fullfile(d, ['.', b, '_', sprintf('%d', round(1e3 * mod(now, 1))), '.csv.part']);
fid = fopen(part, 'w');
fprintf(fid, '%s\n', strjoin(cols, ','));
for i = 1:numel(rows)
    parts = cell(1, numel(cols));
    for j = 1:numel(cols)
        parts{j} = stage1_csv_scalar(rows(i).(cols{j}));
    end
    fprintf(fid, '%s\n', strjoin(parts, ','));
end
fclose(fid);
if exist(filepath, 'file')
    delete(filepath);
end
[ok, msg] = movefile(part, filepath);
if ~ok
    error('stage1:registryRewrite', 'movefile failed: %s', msg);
end
end