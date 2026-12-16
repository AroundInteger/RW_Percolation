function stage1_registry_append_one(filepath, row)
%STAGE1_REGISTRY_APPEND_ONE  Append one normalised row (create file + header if needed).
cols = stage1_registry_columns();
normed = stage1_registry_normalize_rows(row, cols);
row = normed(1);

if ~exist(fileparts(filepath), 'dir') && ~isempty(fileparts(filepath))
    mkdir(fileparts(filepath));
end

if ~exist(filepath, 'file')
    stage1_write_table(row, filepath);
    return;
end

fid = fopen(filepath, 'a');
if fid < 0
    error('stage1:registry', 'Cannot append to %s', filepath);
end
parts = cell(1, numel(cols));
for j = 1:numel(cols)
    parts{j} = stage1_csv_scalar(row.(cols{j}));
end
fprintf(fid, '%s\n', strjoin(parts, ','));
fclose(fid);
end