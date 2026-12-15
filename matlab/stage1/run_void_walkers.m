function out = run_void_walkers(bw_occ, T, L, NW, WAIT, seed)
%RUN_VOID_WALKERS  Ensemble MSD on void sites (bw_occ = OCCUPIED lattice).
%
%   Prefer stage1_walk_simulate / stage1_walk_conv for reproducible RandStream.
%   Legacy arg seed maps to stage1_walk_stream(seed, 0) on MATLAB.

if nargin < 5 || isempty(WAIT)
    WAIT = [20, 5];
end
if nargin < 6
    seed = 1;
end
stream = stage1_walk_stream(seed, 0);
out = stage1_walk_simulate(bw_occ, T, L, NW, WAIT, stream, false);
end