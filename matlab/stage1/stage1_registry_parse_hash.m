function u = stage1_registry_parse_hash(v)
%STAGE1_REGISTRY_PARSE_HASH  uint64 from CSV string or legacy double.
if ischar(v) || (isstring(v) && isscalar(v))
    s = strtrim(char(v));
    u = uint64(str2double(s));
elseif isnumeric(v) && ~isempty(v)
    u = uint64(int64(round(double(v))));
else
    error('stage1:hash', 'Unrecognised add_idx_hash value');
end
end