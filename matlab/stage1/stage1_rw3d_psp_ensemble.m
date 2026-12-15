function [Y, X] = stage1_rw3d_psp_ensemble(bw_occ, T, L, starts, WAIT, stream)
%STAGE1_RW3D_PSP_ENSEMBLE  NW independent scalars (RandStream substreams).
if numel(starts) == 3
    starts = reshape(starts, 1, 3);
else
    starts = reshape(starts, [], 3);
end
NW = size(starts, 1);
Y = zeros(T, 3, NW);
X = zeros(T, 3, NW);
for j = 1:NW
    if NW == 1
        sj = stream;
    else
        sj = stage1_rand_substream(stream, j);
    end
    [Yj, Xj] = stage1_rw3d_psp_scalar(bw_occ, T, L, starts(j, :), WAIT, sj);
    Y(:, :, j) = Yj;
    X(:, :, j) = Xj;
end
end