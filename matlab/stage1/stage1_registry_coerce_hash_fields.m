function rows = stage1_registry_coerce_hash_fields(rows)
for i = 1:numel(rows)
    if isfield(rows, 'add_idx_hash')
        rows(i).add_idx_hash = stage1_hash_field_to_char(rows(i).add_idx_hash);
    end
    if isfield(rows, 'add_idx_hash_v2')
        rows(i).add_idx_hash_v2 = stage1_hash_field_to_char(rows(i).add_idx_hash_v2);
    end
end
end