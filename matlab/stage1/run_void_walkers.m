function out = run_void_walkers(bw, T, L, NW, WAIT, seed)
%RUN_VOID_WALKERS  Ensemble MSD on void sites (wraps RW3D_P_SP + parfor reduction).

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
nw = out.nw_used;

if stage1_use_parfor()
    msd_stack = zeros(T, nw);
    parfor iw = 1:nw %#ok<PARFOR>
        msd_stack(:, iw) = walker_msd_contrib(bw, T, L, rsp(iw, :), WAIT, seed * 1000 + iw);
    end
else
    msd_stack = zeros(T, nw);
    for iw = 1:nw
        msd_stack(:, iw) = walker_msd_contrib(bw, T, L, rsp(iw, :), WAIT, seed * 1000 + iw);
    end
end

out.msd = mean(msd_stack, 2);
out.ok = true;
end

function d2 = walker_msd_contrib(bw, T, L, xyz0, WAIT, wseed)
rng(wseed);
[xyz, ~] = RW3D_P_SP(bw, T, L, xyz0, WAIT);
d2 = (xyz(:, 1) - xyz(1, 1)) .^ 2 + ...
     (xyz(:, 2) - xyz(1, 2)) .^ 2 + ...
     (xyz(:, 3) - xyz(1, 3)) .^ 2;
end