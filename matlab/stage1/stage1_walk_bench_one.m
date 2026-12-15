function timing = stage1_walk_bench_one(L, NW, T_sim, n_tsample)
%STAGE1_WALK_BENCH_ONE  Wall time for one walk task (label + walk).
if nargin < 4
    n_tsample = 150;
end
setup_stage1_path();
timing = struct('L', L, 'NW', NW, 'T_sim', T_sim, 'lattice_s', 0, ...
    'label_s', 0, 'tag_s', 0, 'walk_s', 0, 'total_s', 0);

% Void fraction ~0.69 (near gel), fixed seed for repeatability.
rng(1);
occ = rand(L, L, L) < 0.31;
void = ~occ;
if nnz(void) < NW
    occ = rand(L, L, L) < 0.25;
    void = ~occ;
end

t0 = tic;
topo = nbr6_pbc_build(L);
timing.lattice_s = toc(t0);

t0 = tic;
vc = stage1_void_cluster_info(void, topo);
timing.label_s = toc(t0);

t0 = tic;
free_idx = find(void);
nw = min(NW, numel(free_idx));
wrap_sites = vc.site_on_wrapping_cluster(:);
[stream, ~] = stage1_rand_stream(12345);
perm = stage1_rand_perm(stream, numel(free_idx));
rp = free_idx(perm(1:nw));
tags = wrap_sites(rp);
timing.tag_s = toc(t0);

wait = [20, 5];
t_samples = stage1_log_sample_times(T_sim, n_tsample);
t0 = tic;
stage1_walk_simulate(occ, T_sim, L, NW, wait, stream, ...
    't_samples', t_samples, 'tags', tags);
timing.walk_s = toc(t0);
timing.total_s = timing.lattice_s + timing.label_s + timing.tag_s + timing.walk_s;

fprintf(['bench L=%d NW=%d T=%g: lattice %.2fs label %.2fs tag %.2fs ' ...
    'walk %.2fs total %.2fs\n'], L, NW, T_sim, timing.lattice_s, timing.label_s, ...
    timing.tag_s, timing.walk_s, timing.total_s);
end