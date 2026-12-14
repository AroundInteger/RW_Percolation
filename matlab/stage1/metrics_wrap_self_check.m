function [n_bad, details] = metrics_wrap_self_check(pkg, p_grid, M, phase)
%METRICS_WRAP_SELF_CHECK  Each row must match wrap_at_n at round(p*L^3).
if nargin < 4
    phase = 'void';
end
topo = nbr6_pbc_build(pkg.L);
if strcmp(phase, 'void')
    wcol = M.void_wrap(:);
else
    wcol = M.occ_wrap(:);
end
p_grid = p_grid(:);
n_bad = 0;
details = {};
for j = 1:numel(p_grid)
    n = round(p_grid(j) * pkg.L3);
    w_ref = wrap_at_n(pkg, n, phase, topo);
    if wcol(j) ~= w_ref
        n_bad = n_bad + 1;
        details{end+1} = sprintf('j=%d p=%.6g n=%d got=%d ref=%d', j, p_grid(j), n, wcol(j), w_ref); %#ok<AGROW>
    end
end
end