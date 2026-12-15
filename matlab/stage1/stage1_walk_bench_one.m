function s = stage1_walk_bench_one(L, NW, T_sim, n_tsample)
%STAGE1_WALK_BENCH_ONE  Wall time for one walk task (synthetic lattice).
if nargin < 4
    n_tsample = 150;
end
setup_stage1_path();
rng(1);
occ = rand(L, L, L) > 0.58;
void = ~occ;
if nnz(void) < NW
    occ = rand(L, L, L) > 0.52;
end
wait = [20, 5];
t_samples = stage1_log_sample_times(T_sim, n_tsample);
[stream, ~] = stage1_rand_stream(12345);
tags = false(NW, 1);
t0 = tic;
stage1_walk_simulate(occ, T_sim, L, NW, wait, stream, ...
    't_samples', t_samples, 'tags', tags);
s = toc(t0);
fprintf('bench L=%d NW=%d T=%g n_t=%d -> %.2f s\n', L, NW, T_sim, n_tsample, s);
end