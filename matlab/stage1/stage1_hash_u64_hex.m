function s = stage1_hash_u64_hex(h)
%STAGE1_HASH_U64_HEX  Fixed-width lowercase hex for uint64.
s = lower(dec2hex(uint64(h), 16));
end