function T = metrics_on_p_grid(pkg, p_grid, do_span)
%METRICS_ON_P_GRID  Spanning metrics on a p grid (incremental prefix sweep).

if nargin < 3
    do_span = false;
end

p_grid = p_grid(:);
n = numel(p_grid);
n_target = min(pkg.L3, max(0, round(p_grid * pkg.L3)));
n_built = pkg_sites_built(pkg);

if isempty(p_grid)
    T = struct('p', [], 'p_occ', [], 'occ_wrap', [], 'void_wrap', [], ...
        'occ_span_z', [], 'void_span_z', []);
    return;
end

n_max_req = max(n_target);
if n_max_req > n_built
    p_req = n_max_req / pkg.L3;
    error('metrics_on_p_grid:InsufficientPmax', ...
        ['Lattice has %d sites (effective p_max %.6f) but p_grid needs %d sites (p=%.6f). ', ...
         'Rebuild with kappa_lattice_pbc(..., p_max >= %.6f).'], ...
        n_built, n_built / pkg.L3, n_max_req, p_req, stage1_p_max_for_grid(p_grid, pkg.L));
end

L = pkg.L;
topo = nbr6_pbc_build(L);
occ = false(L, L, L);

[n_work, order] = sort(n_target);
occ_wrap = false(n, 1);
void_wrap = false(n, 1);
occ_span_z = false(n, 1);
void_span_z = false(n, 1);
p_occ = zeros(n, 1);

cursor = 0;
last_nu = -1;
ow = false;
vw = false;
os = false;
vs = false;

for k = 1:n
    nu = n_work(k);
    if nu ~= last_nu
        if nu > cursor
            if nu > 0
                occ(pkg.add_idx(cursor + 1:nu)) = true;
            end
            cursor = nu;
        end
        vo = occ;
        ow = torus_wraps_6(vo, topo);
        vw = torus_wraps_6(~vo, topo);
        if do_span
            os = span_face_open_6(vo, 3);
            vs = span_face_open_6(~vo, 3);
        end
        last_nu = nu;
    end
    j = order(k);
    occ_wrap(j) = ow;
    void_wrap(j) = vw;
    occ_span_z(j) = os;
    void_span_z(j) = vs;
    p_occ(j) = cursor / pkg.L3;
end

T = struct('p', p_grid, 'p_occ', p_occ, 'occ_wrap', occ_wrap, ...
    'void_wrap', void_wrap, 'occ_span_z', occ_span_z, 'void_span_z', void_span_z);
end