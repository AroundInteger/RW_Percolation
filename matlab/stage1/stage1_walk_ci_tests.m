function stage1_walk_ci_tests()
%STAGE1_WALK_CI_TESTS  Octave/MATLAB CI checks for walk separatrix pipeline.
stage1_test_void_wrap_clusters();
stage1_test_walk_blind_ant();
stage1_test_registry_key_unique();
stage1_test_log_msd_sample();
end

function stage1_test_void_wrap_clusters()
L = 12;
occ = true(L, L, L);
% Wrapping void tube along +x at (y,z)=(1,1)
for x = 1:L
    occ(x, 1, 1) = false;
end
% Closed void loop in y–z plane at x=3 (does not span the torus in x)
occ(3, 4:6, 4) = false;
occ(3, 5, 4:6) = false;
% Isolated pocket
occ(8, 8, 8) = false;

void = ~occ;
topo = nbr6_pbc_build(L);
vc = stage1_void_cluster_info(void, topo);
if ~any(vc.cluster_wraps)
    error('wrapCluster:tube', 'Expected a wrapping void cluster (x tube)');
end
n_wrap = sum(vc.cluster_wraps);
n_fin = sum(~vc.cluster_wraps);
if n_wrap < 1 || n_fin < 2
    error('wrapCluster:counts', 'Expected 1+ wrap and 2+ finite clusters (got %d,%d)', ...
        n_wrap, n_fin);
end
% Pocket site must not be on wrapping cluster
[ix, iy, iz] = ind2sub([L, L, L], find(void));
pocket = (ix == 8 & iy == 8 & iz == 8);
if any(vc.site_on_wrapping_cluster(pocket))
    error('wrapCluster:pocket', 'Isolated pocket must not wrap');
end
end

function stage1_test_walk_blind_ant()
L = 8;
rng(42);
occ = rand(L, L, L) > 0.5;
[streamA, ~] = stage1_rand_stream(99);
[streamB, ~] = stage1_rand_stream(99);
[Y1, ~] = stage1_rw3d_psp_scalar(occ, 200, L, [2, 2, 2], [20, 5], streamA);
[Y2, ~] = stage1_rw3d_psp_scalar(occ, 200, L, [2, 2, 2], [0, 0], streamB);
if max(abs(Y1(:) - Y2(:))) < 1e-9
    error('blindAnt:identical', 'Trap and blind paths should differ');
end
end

function stage1_test_registry_key_unique()
k1 = stage1_walk_registry_row_key(100, 0.6, 1, 0.7, 1000, 1e6, [20, 5], 150, 'class3');
k2 = stage1_walk_registry_row_key(100, 0.6, 1, 0.7, 1000, 1e6, [0, 0], 150, 'class3');
k3 = stage1_walk_registry_row_key(100, 0.6, 1, 0.7, 1000, 1e6, [20, 5], 150, 'class3');
if strcmp(k1, k2)
    error('registryKey:wait', 'wait must affect key');
end
if ~strcmp(k1, k3)
    error('registryKey:repeat', 'identical settings must match');
end
end

function stage1_test_log_msd_sample()
% NW=1 so log-accumulate and scalar/ensemble share one RandStream draw sequence.
L = 10;
occ = true(L, L, L);
occ(2:9, 2:9, 2:9) = rand(8, 8, 8) > 0.35;
T = 300;
t_samples = stage1_log_sample_times(T, 25);
[stream1, ~] = stage1_rand_stream(77);
w1 = stage1_walk_simulate(occ, T, L, 1, [20, 5], stream1, 'legacy_full_msd', true);
[stream2, ~] = stage1_rand_stream(77);
tags = false(1, 1);
w2 = stage1_walk_simulate(occ, T, L, 1, [20, 5], stream2, ...
    't_samples', t_samples, 'tags', tags);
for j = 1:numel(t_samples)
    t = t_samples(j);
    if t < 1 || t > T
        continue;
    end
    m_full = w1.msd(t);
    m_samp = w2.sum_r2(1, j) / max(w2.count(1, j), 1);
    if abs(m_full - m_samp) > 1e-5 * max(m_full, 1)
        error('logSample:msd', 'MSD mismatch at t=%d (full=%.6g samp=%.6g)', t, m_full, m_samp);
    end
end
end