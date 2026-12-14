function ok = stage1_validate(mode)
%STAGE1_VALIDATE  Gate checks before Stage 1 science runs (must all pass).
%
%   ok = stage1_validate()           % default 'modest' sizes
%   ok = stage1_validate('quick')  % smaller L, fewer seeds (minutes)
%
%   Tests:
%     1) kappa=0: occupied p_c (torus wrap) ~ 0.3116, void p_c' (torus wrap) ~ 0.688
%     2) High kappa: void-wrap threshold independent of p-grid spacing
%     3) Torus wrapping metric invariant under lattice translation (kappa=0.6)
%     4) Reproducibility: identical pkg.add_idx for fixed (L,kappa,seed)
%
%   Tolerances are loose at modest L; tighten for production reruns.

setup_stage1_path();

if nargin < 1
    mode = 'modest';
end

switch lower(mode)
    case 'quick'
        L = 40;
        n_seed = 3;
        tol_occ = 0.04;
        tol_void = 0.04;
        tol_grid = 0.015;
    otherwise
        L = 80;
        n_seed = 6;
        tol_occ = 0.025;
        tol_void = 0.025;
        tol_grid = 0.012;
end

PC_OCC_TARGET = 0.3116;
PC_VOID_TARGET = 0.688;

p_build = unique(round([0:0.05:0.55, 0.56:0.01:0.96] * 1e6) / 1e6);

fprintf('\n=== STAGE 1 VALIDATION (mode=%s, L=%d) ===\n', mode, L);
fail = {};

%% 1) kappa = 0 thresholds
occ_pc = nan(n_seed, 1);
void_pc = nan(n_seed, 1);
for si = 1:n_seed
    seed = 100 * si;
    pkg = kappa_lattice_pbc(L, 0, seed, 0.96);
    M = metrics_on_p_grid(pkg, p_build);
    occ_pc(si) = threshold_from_nested(M.p, M.occ_wrap, 'up');
    void_pc(si) = threshold_from_nested(M.p, M.void_wrap, 'down');
end
m_occ = mean(occ_pc, 'omitnan');
m_void = mean(void_pc, 'omitnan');
fprintf('kappa=0  occ_wrap p_c = %.4f +/- %.4f  (target %.4f)\n', m_occ, std(occ_pc), PC_OCC_TARGET);
fprintf('kappa=0  void_wrap p_c'' = %.4f +/- %.4f  (target %.4f)\n', m_void, std(void_pc), PC_VOID_TARGET);
if abs(m_occ - PC_OCC_TARGET) > tol_occ
    fail{end+1} = sprintf('kappa=0 occupied p_c off by %.3f', abs(m_occ - PC_OCC_TARGET)); %#ok<AGROW>
end
if abs(m_void - PC_VOID_TARGET) > tol_void
    fail{end+1} = sprintf('kappa=0 void p_c'' off by %.3f', abs(m_void - PC_VOID_TARGET)); %#ok<AGROW>
end

%% 2) p-grid independence at kappa=0.99
kappa_hi = 0.99;
grid_a = unique(round([0:0.1:0.82, 0.82:0.005:0.99] * 1e6) / 1e6);
grid_b = 0.56:0.01:0.96;
grid_c = round((0.001:0.001:0.999)', 6);

max_flag_mismatch = 0;
for si = 1:n_seed
    seed = 200 + si;
    pkg = kappa_lattice_pbc(L, kappa_hi, seed, 0.995);
    grids = {grid_a, grid_b, grid_c};
    ref_p = round((0.5:0.001:0.99)', 3);
    ref_void = metrics_on_p_grid(pkg, ref_p).void_wrap;
    for g = 1:numel(grids)
        pg = grids{g}(:);
        vg = metrics_on_p_grid(pkg, pg).void_wrap;
        for j = 1:numel(pg)
            [~, ir] = min(abs(ref_p - pg(j)));
            if vg(j) ~= ref_void(ir)
                max_flag_mismatch = max_flag_mismatch + 1;
            end
        end
    end
end
fprintf('kappa=0.99 void_wrap flag mismatches vs dense ref = %d (must be 0)\n', max_flag_mismatch);
if max_flag_mismatch > 0
    fail{end+1} = 'kappa=0.99 void_wrap flags depend on p-grid (should not)'; %#ok<AGROW>
end

%% 3) Translation invariance of void_wrap (single lattice)
si = 1;
pkg = kappa_lattice_pbc(L, 0.6, 303, 0.92);
p_test = 0.72;
lat = kappa_lattice_at_p(pkg, p_test);
w0 = torus_wraps_6(~lat);
shift = [mod(randi(L)-1,L)+1, mod(randi(L)-1,L)+1, mod(randi(L)-1,L)+1];
lat2 = circshift(lat, shift);
w1 = torus_wraps_6(~lat2);
fprintf('Translation check void_wrap: %d vs %d (must match)\n', w0, w1);
if w0 ~= w1
    fail{end+1} = 'void_wrap not invariant under translation'; %#ok<AGROW>
end

%% 4) Reproducibility
pkg1 = kappa_lattice_pbc(L, 0.6, 404, 0.9);
pkg2 = kappa_lattice_pbc(L, 0.6, 404, 0.9);
if ~isequal(pkg1.add_idx, pkg2.add_idx)
    fail{end+1} = 'RNG reproducibility failed for pkg.add_idx'; %#ok<AGROW>
else
    fprintf('Reproducibility: pkg.add_idx identical for repeated build.\n');
end

%% Summary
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