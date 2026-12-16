function s = stage1_add_idx_hash_v2_hex(pkg)
%STAGE1_ADD_IDX_HASH_V2_HEX  Lowercase 16-digit hex fingerprint for add_idx.
if isstruct(pkg) && isfield(pkg, 'add_idx')
    h = stage1_add_idx_hash_v2_u64(pkg.add_idx);
else
    h = stage1_add_idx_hash_v2_u64(pkg);
end
s = stage1_hash_u64_hex(h);
end