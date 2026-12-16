function T = stage1_registry_thresholds(pkg)
%STAGE1_REGISTRY_THRESHOLDS  Site-resolved bisection thresholds for one lattice.

T = struct();

t = threshold_wrap_by_sites(pkg, 'occ', 'up');
T.n_occ_wrap = thresh_n(t);
T.p_occ_wrap = thresh_p(t);

t = threshold_wrap_by_sites(pkg, 'void', 'down');
T.n_void_wrap = thresh_n(t);
T.p_void_wrap = thresh_p(t);

axn = 'xyz';
for ax = 1:3
    t = threshold_span_open_by_sites(pkg, 'occ', ax, 'up');
    T.(sprintf('n_occ_span_%c', axn(ax))) = thresh_n(t);
    T.(sprintf('p_occ_span_%c', axn(ax))) = thresh_p(t);
    t = threshold_span_open_by_sites(pkg, 'void', ax, 'down');
    T.(sprintf('n_void_span_%c', axn(ax))) = thresh_n(t);
    T.(sprintf('p_void_span_%c', axn(ax))) = thresh_p(t);
end

t = threshold_span_open_by_sites(pkg, 'occ', 'any', 'up');
T.n_occ_span_any = thresh_n(t);
T.p_occ_span_any = thresh_p(t);
t = threshold_span_open_by_sites(pkg, 'occ', 'all', 'up');
T.n_occ_span_all = thresh_n(t);
T.p_occ_span_all = thresh_p(t);

t = threshold_span_open_by_sites(pkg, 'void', 'any', 'down');
T.n_void_span_any = thresh_n(t);
T.p_void_span_any = thresh_p(t);
t = threshold_span_open_by_sites(pkg, 'void', 'all', 'down');
T.n_void_span_all = thresh_n(t);
T.p_void_span_all = thresh_p(t);
end

function n = thresh_n(t)
if t.found
    n = t.n;
else
    n = NaN;
end
end

function p = thresh_p(t)
if t.found
    p = t.p;
else
    p = NaN;
end
end