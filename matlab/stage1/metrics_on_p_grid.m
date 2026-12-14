function T = metrics_on_p_grid(pkg, p_grid)
%METRICS_ON_P_GRID  Occupied/void spanning metrics at each p on a grid (nested prefix).

p_grid = p_grid(:);
n = numel(p_grid);
occ_wrap = false(n, 1);
void_wrap = false(n, 1);
occ_span_z = false(n, 1);
void_span_z = false(n, 1);
p_occ = zeros(n, 1);

for j = 1:n
    m = percolation_metrics_at_p(pkg, p_grid(j));
    occ_wrap(j) = m.occ_wrap;
    void_wrap(j) = m.void_wrap;
    occ_span_z(j) = m.occ_span_z;
    void_span_z(j) = m.void_span_z;
    p_occ(j) = m.p_occ;
end

T = table(p_grid, p_occ, occ_wrap, void_wrap, occ_span_z, void_span_z, ...
    'VariableNames', {'p', 'p_occ', 'occ_wrap', 'void_wrap', 'occ_span_z', 'void_span_z'});
end