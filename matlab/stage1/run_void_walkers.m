function out = run_void_walkers(bw, T, L, NW, WAIT, seed)
%RUN_VOID_WALKERS  Ensemble MSD on void sites (wraps RW3D_P_SP + parfor reduction).
%
%   T = number of walk steps stored; LW passed to RW3D_P_SP is T.
%   seed offsets walker RNG per worker replicate.

if nargin < 5 || isempty(WAIT)
    WAIT = [20, 5];
end
if nargin < 6
    seed = 1;
end

free_idx = find(~bw);
N_free = numel(free_idx);
out.nfree = N_free;
out.nfree_frac = N_free / numel(bw);
out.nw_used = min(NW, N_free);

if out.nw_used < 2
    out.msd = NaN(T, 1);
    out.ok = false;
    return;
end

rp = free_idx(randperm(N_free, out.nw_used));
[sx, sy, sz] = ind2sub([L, L, L], rp);
rsp = [sx, sy, sz];

msd_acc = zeros(T, 1);
parfor iw = 1:out.nw_used %#ok<PARFOR>
    rng(seed * 1000 + iw);
    [xyz, ~] = RW3D_P_SP(bw, T, L, rsp(iw, :), WAIT);
    d2 = (xyz(:, 1) - xyz(1, 1)) .^ 2 + ...
         (xyz(:, 2) - xyz(1, 2)) .^ 2 + ...
         (xyz(:, 3) - xyz(1, 3)) .^ 2;
    msd_acc = msd_acc + d2;
end

out.msd = msd_acc / out.nw_used;
out.ok = true;
end