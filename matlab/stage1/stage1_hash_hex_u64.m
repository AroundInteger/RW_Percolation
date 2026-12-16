function h = stage1_hash_hex_u64(s)
%STAGE1_HASH_HEX_U64  Parse fixed-width hex to uint64 (no str2double).
s = strtrim(lower(char(s)));
if strncmp(s, '0x', 2)
    s = s(3:end);
end
if isempty(s)
    error('stage1:hashHex', 'Empty hex hash');
end
v = sscanf(s, '%lx', 1);
if isempty(v)
    error('stage1:hashHex', 'Invalid hex hash: %s', s);
end
h = uint64(v);
end