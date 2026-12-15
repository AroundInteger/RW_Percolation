function out = stage1_walk_simulate(bw_occ, T, L, NW, WAIT, stream, do_assert)
%STAGE1_WALK_SIMULATE  Ensemble MSD; bw_occ = OCCUPIED lattice.
if nargin < 7
    do_assert = false;
end
free_idx = find(~bw_occ);
N_free = numel(free_idx);
out.nfree = N_free;
out.nfree_frac = N_free / numel(bw_occ);
out.nw_used = min(NW, N_free);
if out.nw_used < 2
    out.msd = NaN(T, 1);
    out.ok = false;
    return;
end
if isempty(stream)
    rp = free_idx(randperm(N_free, out.nw_used));
else
    perm = randperm(stream, N_free);
    rp = free_idx(perm(1:out.nw_used));
end
[sx, sy, sz] = ind2sub([L, L, L], rp);
starts = [sx, sy, sz];
if do_assert
    stage1_walk_assert_void(bw_occ, starts);
end
[Y, X] = stage1_rw3d_psp_ensemble(bw_occ, T, L, starts, WAIT, stream);
if do_assert
    for iw = 1:size(Y, 3)
        stage1_walk_assert_void(bw_occ, Y(:, :, iw));
    end
end
nw = size(X, 3);
msd = zeros(size(X, 1), 1);
for iw = 1:nw
    d2 = (X(:, 1, iw) - X(1, 1, iw)) .^ 2 + ...
         (X(:, 2, iw) - X(1, 2, iw)) .^ 2 + ...
         (X(:, 3, iw) - X(1, 3, iw)) .^ 2;
    msd = msd + d2;
end
out.msd = msd / nw;
out.ok = true;
end