function m = stage1_registry_mean_void_pc(lattice_registry, L, kappa)
rows = stage1_registry_read_rows(lattice_registry);
m = NaN;
if isempty(rows)
    return;
end
vals = [];
for i = 1:numel(rows)
    r = rows(i);
    if r.L ~= L || abs(r.kappa - kappa) > 1e-9
        continue;
    end
    if isfield(r, 'p_void_wrap') && isfinite(r.p_void_wrap)
        vals(end + 1) = r.p_void_wrap; %#ok<AGROW>
    end
end
if ~isempty(vals)
    m = mean(vals);
end
end