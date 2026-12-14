function out = threshold_wrap_by_sites(pkg, phase, direction)
%THRESHOLD_WRAP_BY_SITES  Wrap threshold resolved to one site in add_idx order.
%
%   phase: 'occ' | 'void'
%   direction: 'up' — first n where phase wraps; 'down' — first n where it stops wrapping

out = struct('p', NaN, 'n', NaN, 'found', false);
topo = nbr6_pbc_build(pkg.L);
occ = false(pkg.L, pkg.L, pkg.L);
L3 = pkg.L3;
N = pkg_sites_built(pkg);

if strcmp(phase, 'occ')
    w_prev = false;
else
    w_prev = true;  % empty lattice: void is all sites, wraps on torus
end

for n = 1:N
    occ(pkg.add_idx(n)) = true;
    if strcmp(phase, 'occ')
        w = torus_wraps_6(occ, topo);
    else
        w = torus_wraps_6(~occ, topo);
    end
    switch lower(direction)
        case 'up'
            if w && ~w_prev
                out.n = n;
                out.p = n / L3;
                out.found = true;
                return;
            end
        case 'down'
            if ~w && w_prev
                out.n = n;
                out.p = n / L3;
                out.found = true;
                return;
            end
        otherwise
            error('direction must be up or down');
    end
    w_prev = w;
end
end