function analyze_stage1(out_dir)
%ANALYZE_STAGE1  Bootstrap summaries of stage1_run CSV outputs (MATLAB).
if nargin < 1
    out_dir = fullfile(fileparts(mfilename('fullpath')), 'output');
end

geom_f = fullfile(out_dir, 'geom_thresholds.csv');
walk_f = fullfile(out_dir, 'walk_alpha.csv');

if isfile(geom_f)
    G = readtable(geom_f);
    vars = {'pc_occ_wrap', 'pc_void_wrap', 'pc_void_span_z'};
    rows = {};
    for kappa = unique(G.kappa)'
        for L = unique(G.L)'
            mask = G.kappa == kappa & G.L == L;
            for vi = 1:numel(vars)
                x = G.(vars{vi})(mask);
                [m, lo, hi] = boot_mean(x);
                rows{end+1} = {kappa, L, vars{vi}, m, lo, hi, sum(mask)}; %#ok<AGROW>
            end
        end
    end
    writetable(cell2table(vertcat(rows{:}), ...
        'VariableNames', {'kappa', 'L', 'metric', 'mean', 'ci_lo', 'ci_hi', 'n_seed'}), ...
        fullfile(out_dir, 'geom_thresholds_summary.csv'));
end

if isfile(walk_f)
    W = readtable(walk_f);
    alpha_vars = W.Properties.VariableNames(startsWith(W.Properties.VariableNames, 'alpha_LW'));
    cross_rows = {};
    for si = 1:height(W)
        p = W.p(si);
        if isnan(p)
            continue;
        end
    end
    % group by seed/kappa: need unique (kappa, seed) sets
    grps = unique(W(:, {'kappa', 'seed'}));
    for gi = 1:height(grps)
        kap = grps.kappa(gi);
        sd = grps.seed(gi);
        mask = W.kappa == kap & W.seed == sd;
        pvec = W.p(mask);
        for av = alpha_vars'
            av = av{1};
            lw = str2double(extractBetween(av, 'alpha_LW', ''));
            avec = W.(av)(mask);
            cross_rows{end+1} = {kap, sd, lw, cross_alpha_p(pvec, avec)}; %#ok<AGROW>
        end
    end
    C = cell2table(vertcat(cross_rows{:}), ...
        'VariableNames', {'kappa', 'seed', 'LW', 'pc_prime'});
    writetable(C, fullfile(out_dir, 'walk_pc_by_seed.csv'));

    summ = {};
    for kap = unique(C.kappa)'
        for lw = unique(C.LW)'
            x = C.pc_prime(C.kappa == kap & C.LW == lw);
            [m, lo, hi] = boot_mean(x);
            summ{end+1} = {kap, lw, m, lo, hi, numel(x)}; %#ok<AGROW>
        end
    end
    writetable(cell2table(vertcat(summ{:}), ...
        'VariableNames', {'kappa', 'LW', 'pc_prime_mean', 'ci_lo', 'ci_hi', 'n_seed'}), ...
        fullfile(out_dir, 'walk_pc_summary.csv'));
end

fprintf('analyze_stage1: wrote summaries under %s\n', out_dir);
end

function [m, lo, hi] = boot_mean(x)
x = x(isfinite(x));
if isempty(x)
    m = NaN;
    lo = NaN;
    hi = NaN;
    return;
end
m = mean(x);
B = 2000;
bs = zeros(B, 1);
for b = 1:B
    bs(b) = mean(x(randi(numel(x), numel(x), 1)));
end
lo = prctile(bs, 16);
hi = prctile(bs, 84);
end