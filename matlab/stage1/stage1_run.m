function stage1_run(varargin)
%STAGE1_RUN  Modest Stage 1 science campaign (corrected lattice + walk convergence).
%
%   stage1_run()                  % MODE = 'stage1' defaults below
%   stage1_run('quick')           % smoke run (~minutes with parpool)
%
%   Prerequisites: stage1_validate() must pass.
%
%   Outputs under matlab/stage1/output/:
%     geom_thresholds.csv      geometric occ/void thresholds per (kappa,L,seed)
%     walk_alpha.csv           alpha(p) at each LW for walk-convergence arm
%     walk_pc_summary.csv        p_c' vs LW with bootstrap CI (per kappa)
%
%   Walk length is NOT tied to L (fixed L_conv, several LW values).

setup_stage1_path();

if nargin >= 1 && ~isempty(varargin{1})
    MODE = varargin{1};
else
    MODE = 'stage1';
end

out_dir = fullfile(fileparts(mfilename('fullpath')), 'output');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

switch lower(MODE)
    case 'test'
        KAPPA_LIST = [0, 1.0];
        L_LIST = [24];
        L_CONV = 24;
        LW_LIST = [800, 2000];
        NW = 40;
        N_SEED_GEOM = 2;
        N_SEED_WALK = 1;
        DP_FINE = 0.02;
    case 'quick'
        KAPPA_LIST = [0, 0.6];
        L_LIST = [40, 60];
        L_CONV = 60;
        LW_LIST = [5000, 20000];
        NW = 150;
        N_SEED_GEOM = 3;
        N_SEED_WALK = 2;
        DP_FINE = 0.01;
    otherwise
        KAPPA_LIST = [0, 0.6, 0.95, 1.0];
        L_LIST = [50, 100, 200];
        L_CONV = 100;
        LW_LIST = [1e4, 4e4, 1.6e5, 6.4e5];
        NW = 3000;
        N_SEED_GEOM = 12;
        N_SEED_WALK = 6;
        DP_FINE = 0.005;
end

DP_COARSE = 0.10;
WAIT = [20, 5];
T_SIM = round(max(LW_LIST) / 10);  % one long walk; alphas read from prefixes

WIN_GEOM = struct('k0', [0.55, 0.78], 'k06', [0.60, 0.82], ...
    'k095', [0.75, 0.96], 'k1', [0.85, 0.995]);

if ~stage1_is_octave()
    if isempty(gcp('nocreate'))
        try
            parpool('local');
        catch ME
            fprintf('Warning: no parpool (%s)\n', ME.message);
        end
    end
end

fprintf('\n=== STAGE 1 RUN (mode=%s) ===\n', MODE);
fprintf('Output: %s\n', out_dir);

do_span_geom = ~ismember(lower(MODE), {'quick', 'test'});

geom_rows = struct('kappa', {}, 'L', {}, 'seed', {}, 'pc_occ_wrap', {}, ...
    'pc_void_wrap', {}, 'pc_occ_span_z', {}, 'pc_void_span_z', {});
walk_rows = {};

%% Geometric FSS arm (same pkg for occ + void thresholds)
for kappa = KAPPA_LIST
    win = pick_win(kappa, WIN_GEOM);
    [p_all, ~] = stage1_p_grid(win(1), win(2), DP_FINE, DP_COARSE);
    for L = L_LIST
        p_max = stage1_build_p_cap(stage1_p_max_for_grid(p_all, L));
        for si = 1:N_SEED_GEOM
            seed = 100 * si + round(kappa * 1000);
            pkg = kappa_lattice_pbc(L, kappa, seed, p_max);
            M = metrics_on_p_grid(pkg, p_all, do_span_geom);
            geom_rows(end+1) = struct( ... %#ok<AGROW>
                'kappa', kappa, 'L', L, 'seed', seed, ...
                'pc_occ_wrap', threshold_from_nested(M.p, M.occ_wrap, 'up'), ...
                'pc_void_wrap', threshold_from_nested(M.p, M.void_wrap, 'down'), ...
                'pc_occ_span_z', threshold_from_nested(M.p, M.occ_span_z, 'up'), ...
                'pc_void_span_z', threshold_from_nested(M.p, M.void_span_z, 'down'));
        end
        fprintf('Geom kappa=%.2f L=%d  (%d seeds)\n', kappa, L, N_SEED_GEOM);
    end
end

stage1_write_table(geom_rows, fullfile(out_dir, 'geom_thresholds.csv'));

%% Walk convergence arm (DEPRECATED — use stage1_walk_conv)
fprintf(['WARNING: stage1_run walk arm is deprecated and may be removed; ' ...
    'use stage1_walk_conv with lattice_registry.\n']);
DO_WALK = ismember(lower(MODE), {'test'});  % off except tiny CI legacy hook
if DO_WALK
for kappa = KAPPA_LIST
    win = pick_win(kappa, WIN_GEOM);
    [p_all, is_meas] = stage1_p_grid(win(1), win(2), DP_FINE, DP_COARSE);
    p_meas = p_all(is_meas);
    p_max = stage1_build_p_cap(stage1_p_max_for_grid(p_all, L_CONV));
    L = L_CONV;

    for si = 1:N_SEED_WALK
        seed = 500 * si + round(kappa * 1000);
        pkg = kappa_lattice_pbc(L, kappa, seed, p_max);

        for pj = 1:numel(p_meas)
            p = p_meas(pj);
            lat = kappa_lattice_at_p(pkg, p);
            bw = lat;  % OCCUPIED mask for RW3D_P_SP (void walkers)
            if nnz(bw) / numel(bw) < 0.02
                continue;
            end
            wout = run_void_walkers(bw, T_SIM, L, NW, WAIT, seed + pj);
            if ~wout.ok
                continue;
            end
            row = struct('kappa', kappa, 'L', L, 'seed', seed, 'p', p, ...
                'nfree_frac', wout.nfree_frac, 'nw_used', wout.nw_used, 'T_sim', T_SIM);
            for LW = LW_LIST
                fit_hi = min(T_SIM, round(LW / 10));
                if fit_hi < 10
                    continue;
                end
                [a, r2, flo, fhi] = alpha_from_msd(wout.msd, LW);
                row.(sprintf('alpha_LW%d', LW)) = a;
                row.(sprintf('r2_LW%d', LW)) = r2;
                row.(sprintf('fit_hi_LW%d', LW)) = fhi;
            end
            walk_rows{end+1} = row; %#ok<AGROW>
        end
        fprintf('Walk kappa=%.2f seed=%d done\n', kappa, si);
    end
end
end

if ~isempty(walk_rows)
    stage1_write_table([walk_rows{:}], fullfile(out_dir, 'walk_alpha.csv'));
end

fprintf('\nRun analyze_stage1 (Python or MATLAB) on output CSVs.\n');
fprintf('=== STAGE 1 RUN COMPLETE ===\n');
end

function win = pick_win(kappa, W)
if kappa <= 0.01
    win = W.k0;
elseif kappa <= 0.75
    win = W.k06;
elseif kappa < 1
    win = W.k095;
else
    win = W.k1;
end
end