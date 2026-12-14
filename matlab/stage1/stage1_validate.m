function ok = stage1_validate(mode)
%STAGE1_VALIDATE  Gate checks before Stage 1 science runs (must all pass).

setup_stage1_path();

if nargin < 1
    mode = 'modest';
end

switch lower(mode)
    case 'test'
        L = 24;
        n_seed = 2;
        n_seed_grid = 1;
        tol_occ = 0.06;
        tol_void = 0.06;
    case 'quick'
        L = 40;
        n_seed = 3;
        tol_occ = 0.04;
        tol_void = 0.04;
    otherwise
        L = 80;
        n_seed = 6;
        tol_occ = 0.025;
        tol_void = 0.025;
end

if ~exist('n_seed_grid', 'var')
    n_seed_grid = min(n_seed, 3);
    if strcmp(mode, 'test')
        n_seed_grid = 1;
    end
end

PC_OCC_TARGET = 0.3116;
PC_VOID_TARGET = 0.688;

fprintf('\n=== STAGE 1 VALIDATION (mode=%s, L=%d) ===\n', mode, L);
fail = {};

%% 1) kappa = 0 — site-resolved torus-wrap thresholds (full growth to cover void loss)
occ_pc = nan(n_seed, 1);
void_pc = nan(n_seed, 1);
p_cov = stage1_build_p_cap(stage1_p_max_for_grid([0.72; 0.99], L));
for si = 1:n_seed
    seed = 100 * si;
    pkg = kappa_lattice_pbc(L, 0, seed, p_cov);
    tout = threshold_wrap_by_sites(pkg, 'occ', 'up');
    tvoid = threshold_wrap_by_sites(pkg, 'void', 'down');
    if ~tout.found || ~tvoid.found
        fail{end+1} = sprintf('seed %d: wrap crossing not found (occ=%d void=%d)', ...
            seed, tout.found, tvoid.found); %#ok<AGROW>
        continue;
    end
    [cross_ok, msg] = assert_wrap_crossing(pkg, tout, 'occ');
    if ~cross_ok
        fail{end+1} = sprintf('seed %d occ: %s', seed, msg); %#ok<AGROW>
    end
    [cross_ok, msg] = assert_wrap_crossing(pkg, tvoid, 'void');
    if ~cross_ok
        fail{end+1} = sprintf('seed %d void: %s', seed, msg); %#ok<AGROW>
    end
    occ_pc(si) = tout.p;
    void_pc(si) = tvoid.p;
end
m_occ = mean(occ_pc, 'omitnan');
m_void = mean(void_pc, 'omitnan');
fprintf('kappa=0  occ_wrap p_c = %.4f +/- %.4f  (target %.4f, site-resolved)\n', ...
    m_occ, std(occ_pc, 'omitnan'), PC_OCC_TARGET);
fprintf('kappa=0  void_wrap p_c'' = %.4f +/- %.4f  (target %.4f, site-resolved)\n', ...
    m_void, std(void_pc, 'omitnan'), PC_VOID_TARGET);
if abs(m_occ - PC_OCC_TARGET) > tol_occ
    fail{end+1} = sprintf('kappa=0 occupied p_c off by %.3f', abs(m_occ - PC_OCC_TARGET)); %#ok<AGROW>
end
if abs(m_void - PC_VOID_TARGET) > tol_void
    fail{end+1} = sprintf('kappa=0 void p_c'' off by %.3f', abs(m_void - PC_VOID_TARGET)); %#ok<AGROW>
end

%% 2) p-grid independence at kappa=0.99
kappa_hi = 0.99;
if strcmp(mode, 'test')
    p_coarse = (0.56:0.06:0.90)';
    p_fine = (0.56:0.02:0.90)';
    L_k99 = L;
elseif strcmp(mode, 'quick')
    p_coarse = (0.56:0.05:0.92)';
    p_fine = (0.56:0.01:0.92)';
    L_k99 = min(L, 32);
else
    p_coarse = unique(round([0:0.1:0.82, 0.82:0.02:0.99] * 1e6) / 1e6)';
    p_fine = (0.56:0.005:0.96)';
    L_k99 = L;
end

p_req_k99 = stage1_p_max_for_grid([p_coarse; p_fine], L_k99);
grid_bad = 0;
for si = 1:n_seed_grid
    seed = 200 + si;
    pkg = kappa_lattice_pbc(L_k99, kappa_hi, seed, p_req_k99);
    ref = threshold_wrap_by_sites(pkg, 'void', 'down');
    Mc = metrics_on_p_grid(pkg, p_coarse, false);
    Mf = metrics_on_p_grid(pkg, p_fine, false);
    [bad_c, ~] = metrics_wrap_self_check(pkg, p_coarse, Mc, 'void');
    [bad_f, ~] = metrics_wrap_self_check(pkg, p_fine, Mf, 'void');
    [bad_x, ~] = assert_equal_n_wrap_agree(pkg, p_coarse, Mc, p_fine, Mf, 'void');
    pc_c = threshold_from_nested(Mc.p, Mc.void_wrap, 'down');
    pc_f = threshold_from_nested(Mf.p, Mf.void_wrap, 'down');
    fprintf('kappa=0.99 seed %d  site-resolved p''=%.4f (n=%d)  coarse=%.4f  fine=%.4f  ', ...
        seed, ref.p, ref.n, pc_c, pc_f);
    fprintf('wrap self-check bad=%d/%d/%d\n', bad_c, bad_f, bad_x);
    grid_bad = grid_bad + bad_c + bad_f + bad_x;
    if ~ref.found
        fail{end+1} = sprintf('kappa=0.99 seed %d: site-resolved void threshold not found', seed); %#ok<AGROW>
    end
end
fprintf('kappa=0.99 total wrap consistency errors = %d (must be 0)\n', grid_bad);
if grid_bad > 0
    fail{end+1} = 'kappa=0.99 void_wrap inconsistent with site-count prefixes (see self-check)'; %#ok<AGROW>
end

% p_max-independent prefix (same seed, different requested p_max)
pkg_lo = kappa_lattice_pbc(L_k99, kappa_hi, 9991, 0.92);
pkg_hi = kappa_lattice_pbc(L_k99, kappa_hi, 9991, stage1_build_p_cap(0.92));
n_pre = min(pkg_sites_built(pkg_lo), round(0.88 * L_k99^3));
if ~isequal(pkg_lo.add_idx(1:n_pre), pkg_hi.add_idx(1:n_pre))
    fail{end+1} = 'add_idx prefix depends on requested p_max (RNG must be fixed to p_cap)'; %#ok<AGROW>
else
    fprintf('kappa=0.99 p_max-independence: add_idx prefix matches for n<=%d.\n', n_pre);
end

%% 3) Translation invariance (torus void wrap + periodic 6N cluster sizes)
pkg = kappa_lattice_pbc(L, 0.6, 303, stage1_build_p_cap(0.75));
L3 = pkg.L3;
N = pkg_sites_built(pkg);
topo = nbr6_pbc_build(pkg.L);
tvoid = threshold_wrap_by_sites(pkg, 'void', 'down');
if tvoid.found
    n_loss = tvoid.n;
    n_wrap_side = max(1, n_loss - 1);
    n_half = max(1, floor(n_loss / 2));
    test_ns = unique(max(1, min(N, [n_wrap_side, n_half, n_loss, ...
        min(N, n_loss + round(0.04 * L3))])));
    fprintf('Translation: void still wraps at n=%d (w=%d); loss at n=%d\n', ...
        n_wrap_side, wrap_at_n(pkg, n_wrap_side, 'void', topo), n_loss);
else
    test_ns = unique(max(1, min(N, [round(0.55 * L3), round(0.65 * L3), round(0.72 * L3)])));
    fprintf('Translation: void-loss crossing not found — using fixed n fractions.\n');
end

trans_ok = true;
for n_test = test_ns(:)'
    lat = lattice_occ_at_n(pkg, n_test);
    void = ~lat;
    w0 = torus_wraps_6(void, topo);
    sz0 = component_sizes_periodic(void, topo);
    shift = [randi(L), randi(L), randi(L)];
    lat2 = circshift(lat, shift);
    void2 = ~lat2;
    w1 = torus_wraps_6(void2, topo);
    sz1 = component_sizes_periodic(void2, topo);
    if w0 ~= w1 || ~isequal(sz0, sz1)
        trans_ok = false;
        fprintf('Translation fail at n=%d (p=%.4f): wrap %d vs %d, periodic sizes match=%d\n', ...
            n_test, n_test / L3, w0, w1, isequal(sz0, sz1));
    end
end
fprintf('Translation check at %d n-values (wrap+cluster sizes): %s\n', ...
    numel(test_ns), mat2str(trans_ok));
if ~trans_ok
    fail{end+1} = 'void_wrap / cluster sizes not invariant under translation'; %#ok<AGROW>
end

%% 4) κ-lattice construction fingerprint (L=20, κ=0.6, seed 42)
try
    stage1_kappa_addidx_regression();
    fprintf('kappa_lattice add_idx regression checksum: OK (fenwick/swap-frontier build).\n');
catch ME
    fail{end+1} = sprintf('kappa add_idx regression: %s', ME.message); %#ok<AGROW>
end

%% 5) Reproducibility
pkg1 = kappa_lattice_pbc(L, 0.6, 404, 0.9);
pkg2 = kappa_lattice_pbc(L, 0.6, 404, 0.9);
if ~isequal(pkg1.add_idx, pkg2.add_idx)
    fail{end+1} = 'RNG reproducibility failed for pkg.add_idx'; %#ok<AGROW>
else
    fprintf('Reproducibility: pkg.add_idx identical for repeated build.\n');
end

if isempty(fail)
    fprintf('\n*** STAGE 1 VALIDATION PASSED ***\n\n');
    ok = true;
else
    fprintf('\n*** STAGE 1 VALIDATION FAILED ***\n');
    for k = 1:numel(fail)
        fprintf('  - %s\n', fail{k});
    end
    fprintf('\n');
    ok = false;
end
end