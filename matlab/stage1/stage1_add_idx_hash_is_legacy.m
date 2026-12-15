function tf = stage1_add_idx_hash_is_legacy(v)
%STAGE1_ADD_IDX_HASH_IS_LEGACY  True for saturated / useless v1 fingerprints.
s = stage1_hash_field_to_char(v);
if isempty(s)
    tf = false;
    return;
end
if any(strcmpi(s, {'9223372036854775807', '9223372036854775808'}))
    tf = true;
    return;
end
if ~isempty(strfind(lower(s), 'e'))
    tf = str2double(s) >= 9e18;
    return;
end
tf = false;
end