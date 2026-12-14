function c = stage1_add_idx_checksum(pkg)
%STAGE1_ADD_IDX_CHECKSUM  float fingerprint (Octave/MATLAB stable).
idx = double(pkg.add_idx(:));
ii = (1:numel(idx))';
c = sum(idx .* (ii .^ 2)) + 0.5 * sum(idx);
end