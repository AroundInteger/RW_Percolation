function stage1_walk_registry_append_one(filepath, row, cols)
if nargin < 3
    cols = stage1_walk_registry_columns([]);
end
if ~exist(fileparts(filepath), 'dir') && ~isempty(fileparts(filepath))
    mkdir(fileparts(filepath));
end
if ~exist(filepath, 'file')
    fid = fopen(filepath, 'w');
    fprintf(fid, '%s\n', strjoin(cols, ','));
    fclose(fid);
end
fid = fopen(filepath, 'a');
parts = cell(1, numel(cols));
for j = 1:numel(cols)
    name = cols{j};
    if isfield(row, name)
        parts{j} = stage1_csv_scalar(row.(name));
    else
        parts{j} = '';
    end
end
fprintf(fid, '%s\n', strjoin(parts, ','));
fclose(fid);
end