function out = threshold_span_open_by_sites(pkg, phase, ax, direction)
%THRESHOLD_SPAN_OPEN_BY_SITES  Open face-span threshold to one site (bisection).
%
%   ax: 1,2,3 (x,y,z), 'any', or 'all'.  direction 'up' / 'down' as for wrap.

out = struct('p', NaN, 'n', NaN, 'found', false);
N = pkg_sites_built(pkg);
L3 = pkg.L3;
if N == 0
    return;
end

phase = lower(phase);
direction = lower(direction);

s0 = span_at_n(pkg, 0, phase, ax);
sN = span_at_n(pkg, N, phase, ax);

switch direction
    case 'up'
        if s0
            return;
        end
        if ~sN
            return;
        end
        lo = 0;
        hi = N;
        while hi - lo > 1
            mid = floor((lo + hi) / 2);
            if span_at_n(pkg, mid, phase, ax)
                hi = mid;
            else
                lo = mid;
            end
        end
        n_star = hi;
        if ~span_at_n(pkg, n_star, phase, ax) || span_at_n(pkg, n_star - 1, phase, ax)
            return;
        end
    case 'down'
        if ~s0
            return;
        end
        if sN
            return;
        end
        lo = 0;
        hi = N;
        while hi - lo > 1
            mid = floor((lo + hi) / 2);
            if span_at_n(pkg, mid, phase, ax)
                lo = mid;
            else
                hi = mid;
            end
        end
        n_star = hi;
        if span_at_n(pkg, n_star, phase, ax) || ~span_at_n(pkg, n_star - 1, phase, ax)
            return;
        end
    otherwise
        error('direction must be up or down');
end

out.n = n_star;
out.p = n_star / L3;
out.found = true;
end