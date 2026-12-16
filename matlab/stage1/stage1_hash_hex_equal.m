function tf = stage1_hash_hex_equal(a, b)
%STAGE1_HASH_HEX_EQUAL  Case-insensitive exact hex string compare.
sa = strtrim(lower(char(a)));
sb = strtrim(lower(char(b)));
if strncmp(sa, '0x', 2)
    sa = sa(3:end);
end
if strncmp(sb, '0x', 2)
    sb = sb(3:end);
end
tf = strcmp(sa, sb);
end