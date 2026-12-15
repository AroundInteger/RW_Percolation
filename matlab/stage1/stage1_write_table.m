function stage1_write_table(S, filepath)
%STAGE1_WRITE_TABLE  Write struct array to CSV (Octave + MATLAB).
if isempty(S)
    fclose(fopen(filepath, 'w'));
    return;
end
if isstruct(S) && numel(S) > 1
    rows = S(:);
elseif isstruct(S)
    rows = S;
else
    writetable(S, filepath);
    return;
end

fn = fieldnames(rows);
fid = fopen(filepath, 'w');
fprintf(fid, '%s\n', strjoin(fn, ','));
for i = 1:numel(rows)
    parts = cell(1, numel(fn));
    for j = 1:numel(fn)
        parts{j} = stage1_csv_scalar(rows(i).(fn{j}));
    end
    fprintf(fid, '%s\n', strjoin(parts, ','));
end
fclose(fid);
end