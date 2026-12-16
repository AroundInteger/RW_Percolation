function out = threshold_wrap_by_sites(pkg, phase, direction)
%THRESHOLD_WRAP_BY_SITES  Wrap threshold to one site via monotone binary search.
%
%   Along nested prefixes occ(add_idx(1:n)), torus wrap is monotone:
%     occ 'up'   — false ... false | true ... true  (first true n)
%     void 'down'— true  ... true  | false ... false (first false n)

out = struct('p', NaN, 'n', NaN, 'found', false);
topo = nbr6_pbc_build(pkg.L);
L3 = pkg.L3;
N = pkg_sites_built(pkg);

if N == 0
    return;
end

phase = lower(phase);
direction = lower(direction);

w0 = wrap_at_n(pkg, 0, phase, topo);
wN = wrap_at_n(pkg, N, phase, topo);

switch direction
    case 'up'
        if w0
            return;
        end
        if ~wN
            return;
        end
        lo = 0;
        hi = N;
        while hi - lo > 1
            mid = floor((lo + hi) / 2);
            if wrap_at_n(pkg, mid, phase, topo)
                hi = mid;
            else
                lo = mid;
            end
        end
        n_star = hi;
        if ~wrap_at_n(pkg, n_star, phase, topo) || wrap_at_n(pkg, n_star - 1, phase, topo)
            return;
        end
    case 'down'
        if ~w0
            return;
        end
        if wN
            return;
        end
        lo = 0;
        hi = N;
        while hi - lo > 1
            mid = floor((lo + hi) / 2);
            if wrap_at_n(pkg, mid, phase, topo)
                lo = mid;
            else
                hi = mid;
            end
        end
        n_star = hi;
        if wrap_at_n(pkg, n_star, phase, topo) || ~wrap_at_n(pkg, n_star - 1, phase, topo)
            return;
        end
    otherwise
        error('direction must be up or down');
end

out.n = n_star;
out.p = n_star / L3;
out.found = true;
end