function u = stage1_registry_parse_hash(v)
%STAGE1_REGISTRY_PARSE_HASH  v1 uint64 from CSV (legacy small-lattice only).
s = stage1_hash_field_to_char(v);
if isempty(s)
    error('stage1:hash', 'Unrecognised add_idx_hash value');
end
if stage1_add_idx_hash_is_legacy(s)
    u = uint64(9223372036854775807);
    return;
end
u = uint64(str2double(s));
end