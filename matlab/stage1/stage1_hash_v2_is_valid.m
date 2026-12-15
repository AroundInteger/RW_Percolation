function tf = stage1_hash_v2_is_valid(v)
%STAGE1_HASH_V2_IS_VALID  True for 16-char hexadecimal v2 fingerprints.
s = strtrim(lower(stage1_hash_field_to_char(v)));
if numel(s) ~= 16
    tf = false;
    return;
end
tf = all((s >= '0' & s <= '9') | (s >= 'a' & s <= 'f'));
end