function [n_bad, details] = assert_equal_n_wrap_agree(pkg, p_grid_a, Ma, p_grid_b, Mb, phase)
%ASSERT_EQUAL_N_WRAP_AGREE  Intersection of site counts: same wrap on both grids and vs wrap_at_n.
if nargin < 6
    phase = 'void';
end
topo = nbr6_pbc_build(pkg.L);
if strcmp(phase, 'void')
    wa = Ma.void_wrap(:);
    wb = Mb.void_wrap(:);
else
    wa = Ma.occ_wrap(:);
    wb = Mb.occ_wrap(:);
end
na = unique(round(p_grid_a(:) * pkg.L3));
nb = unique(round(p_grid_b(:) * pkg.L3));
common = intersect(na, nb);
n_bad = 0;
details = {};
for n = common(:)'
    ja = find(round(p_grid_a(:) * pkg.L3) == n, 1, 'first');
    jb = find(round(p_grid_b(:) * pkg.L3) == n, 1, 'first');
    w_ref = wrap_at_n(pkg, n, phase, topo);
    if wa(ja) ~= wb(jb) || wa(ja) ~= w_ref
        n_bad = n_bad + 1;
        details{end+1} = sprintf('n=%d ref=%d gridA=%d gridB=%d', n, w_ref, wa(ja), wb(jb)); %#ok<AGROW>
    end
end
end