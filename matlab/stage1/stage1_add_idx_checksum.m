function c = stage1_add_idx_checksum(pkg)
%STAGE1_ADD_IDX_CHECKSUM  uint64 fingerprint (exact integer comparison).
idx = double(pkg.add_idx(:));
ii = (1:numel(idx))';
acc = sum(idx .* (ii .^ 2)) + 0.5 * sum(idx);
c = uint64(int64(round(acc)));
end