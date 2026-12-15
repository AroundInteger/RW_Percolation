function h = stage1_add_idx_hash_v2_u64(idx)
%STAGE1_ADD_IDX_HASH_V2_U64  64-bit fingerprint (uint32 mix; MATLAB + Octave).
idx = uint32(idx(:));
h1 = uint32(2166136261);
h2 = uint32(16777619);
n = numel(idx);
for i = 1:n
    x = idx(i);
    h1 = bitxor(h1, x);
    h1 = uint32(mod(double(h1) * 16777619, 4294967296));
    h2 = uint32(mod(double(h2) * 2654435761 + double(x), 4294967296));
end
h = bitor(bitshift(uint64(h2), 32), uint64(h1));
end