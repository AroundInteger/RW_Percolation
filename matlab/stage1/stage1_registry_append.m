function stage1_registry_append(filepath, new_rows)
%STAGE1_REGISTRY_APPEND  Append struct rows to registry CSV (stable column order).
if isempty(new_rows)
    return;
end
if ~isstruct(new_rows)
    error('new_rows must be a struct array');
end
cols = stage1_registry_columns();
[existing, ~] = stage1_registry_read(filepath);
existing_norm = stage1_registry_normalize_rows(existing, cols);
new_norm = stage1_registry_normalize_rows(new_rows, cols);

if isempty(existing_norm)
    all_rows = new_norm(:);
else
    all_rows = [existing_norm(:); new_norm(:)]; %#ok<AGROW>
end

stage1_write_table(all_rows, filepath);
end