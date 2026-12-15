function stage1_walk_ci_tests()
%STAGE1_WALK_CI_TESTS  Octave/MATLAB CI checks for walk separatrix pipeline.
stage1_test_void_wrap_clusters();
stage1_test_void_cluster_equiv_legacy();
stage1_test_void_cluster_label_perf();
stage1_test_walk_conv_l_list_first();
stage1_test_walk_blind_ant();
stage1_test_registry_key_unique();
stage1_test_log_msd_sample();
end

function stage1_test_void_wrap_clusters()
L = 12;
occ = true(L, L, L);
for x = 1:L
    occ(x, 1, 1) = false;
end
occ(3, 4:6, 4) = false;
occ(3, 5, 4:6) = false;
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
[ix, iy, iz] = ind2sub([L, L, L], find(void));
pocket = (ix == 8 & iy == 8 & iz == 8);
if any(vc.site_on_wrapping_cluster(pocket))
    error('wrapCluster:pocket', 'Isolated pocket must not wrap');
end
end

function stage1_test_void_cluster_equiv_legacy()
% Hand-built tube / loop / pocket (same as wrap test).
L = 12;
occ = true(L, L, L);
for x = 1:L
    occ(x, 1, 1) = false;
end
occ(3, 4:6, 4) = false;
occ(3, 5, 4:6) = false;
occ(8, 8, 8) = false;
compare_void_info(~occ, L);

% Random lattices L=8..16 at several void fractions.
for L = 8:16
    for seed = 1:4
        rng(seed + 100 * L);
        for p_occ = [0.25, 0.5, 0.69, 0.85]
            void = rand(L, L, L) >= p_occ;
            compare_void_info(void, L);
        end
    end
end
end

function compare_void_info(void, L)
topo = nbr6_pbc_build(L);
fast = stage1_void_cluster_info(void, topo);
slow = void_cluster_info_legacy(void, topo);
if fast.n_cluster ~= slow.n_cluster
    error('voidEquiv:ncl', 'L=%d n_cluster %d vs %d', L, fast.n_cluster, slow.n_cluster);
end
if ~isequal(fast.cluster_wraps, slow.cluster_wraps)
    error('voidEquiv:wrap', 'L=%d wrap flags differ', L);
end
if ~isequal(fast.cluster_sizes, slow.cluster_sizes)
    error('voidEquiv:size', 'L=%d cluster sizes differ', L);
end
if abs(fast.P_inf - slow.P_inf) > 1e-12
    error('voidEquiv:Pinf', 'L=%d P_inf differ', L);
end
if ~isequal(fast.site_on_wrapping_cluster, slow.site_on_wrapping_cluster)
    error('voidEquiv:site', 'L=%d site_wrap differ', L);
end
end

function info = void_cluster_info_legacy(void, topo)
void = logical(void(:));
L = topo.L;
nbr = topo.nbr;
N = numel(void);
labels = zeros(N, 1, 'int32');
seen = false(N, 1);
q = zeros(N, 1, 'int32');
cid = 0;
for s = 1:N
    if ~void(s) || seen(s)
        continue;
    end
    cid = cid + 1;
    head = 1;
    tail = 1;
    q(tail) = int32(s);
    seen(s) = true;
    labels(s) = cid;
    while head <= tail
        v = q(head);
        head = head + 1;
        for d = 1:6
            u = nbr(v, d);
            if void(u) && ~seen(u)
                seen(u) = true;
                tail = tail + 1;
                q(tail) = u;
                labels(u) = cid;
            end
        end
    end
end
void3 = reshape(void, L, L, L);
wraps = false(cid, 1);
sizes = zeros(cid, 1);
for k = 1:cid
    mk = void3 & reshape(labels == k, L, L, L);
    sizes(k) = nnz(mk);
    wraps(k) = torus_wraps_6(mk, topo);
end
site_wrap = false(N, 1);
m = labels > 0;
site_wrap(m) = wraps(labels(m));
info.n_cluster = cid;
info.cluster_wraps = wraps;
info.cluster_sizes = sizes;
info.site_on_wrapping_cluster = reshape(site_wrap, L, L, L);
info.P_inf = nnz(void & site_wrap) / max(nnz(void), 1);
end

function stage1_test_void_cluster_label_perf()
L = 48;
rng(42 + L);
occ = rand(L, L, L) < 0.31;
void = ~occ;
topo = nbr6_pbc_build(L);
t0 = tic;
stage1_void_cluster_info(void, topo);
el = toc(t0);
fprintf('void_cluster_info L=%d (void~%.3f) label time %.3f s\n', L, nnz(void) / numel(void), el);
if el > 10
    error('voidLabel:perf', 'L=%d labelling %.2fs exceeds CI budget 10s', L, el);
end
% Larger L timings are reported offline (Octave is slow); MATLAB is ~O(L^3) once.
if ~stage1_is_octave()
    for Lbig = [100, 200]
        rng(42 + Lbig);
        void2 = rand(Lbig, Lbig, Lbig) >= 0.31;
        topo2 = nbr6_pbc_build(Lbig);
        t0 = tic;
        stage1_void_cluster_info(void2, topo2);
        fprintf('void_cluster_info L=%d label time %.3f s (MATLAB CI)\n', Lbig, toc(t0));
    end
end
end

function stage1_test_walk_conv_l_list_first()
% README-style call: first argument is L_list, not mode.
here = fileparts(mfilename('fullpath'));
lat_reg = fullfile(here, 'output', 'ci_no_such_lattice_registry.csv');
walk_reg = fullfile(here, 'output', 'ci_void_conv_walk.csv');
if exist(walk_reg, 'file')
    delete(walk_reg);
end
try
    stage1_walk_conv('L_list', 9999, 'kappa_list', 0, 'replicas', 1, ...
        'lattice_registry', lat_reg, 'walk_registry', walk_reg, 'n_workers', 0);
catch ME
    error('walkConv:l_list', 'Unexpected error: %s', ME.message);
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