function [p_thr, details] = threshold_bisect_grid(p_grid, values, criterion)
%THRESHOLD_BISECT_GRID  Monotone crossing threshold on an ascending p grid.
%
%   criterion: 'wrap_up' — value false at low p, true at high p (first 0.5 crossing up)
%              'wrap_down' — value true at low p, false at high p (void span down)
%
%   values(i) is the boolean metric at p_grid(i) from NESTED lattices (prefix of same order).

if nargin < 3
    criterion = 'wrap_up';
end

p_grid = p_grid(:)';
values = logical(values(:)');

p_thr = NaN;
details = struct('p_grid', p_grid, 'values', values, 'cross_idx', NaN);

if isempty(p_grid)
    return;
end

switch criterion
    case 'wrap_up'
        want = find(values, 1, 'first');
        if isempty(want)
            return;
        end
        if want == 1
            p_thr = p_grid(1);
            details.cross_idx = 1;
            return;
        end
        i0 = want - 1;
        i1 = want;
        t = 0.5;
        p_thr = p_grid(i0) + t * (p_grid(i1) - p_grid(i0));
        details.cross_idx = i1;
    case 'wrap_down'
        % true at low p, false at high — void spanning lost
        for i = 1:numel(values) - 1
            if values(i) && ~values(i + 1)
                p_thr = 0.5 * (p_grid(i) + p_grid(i + 1));
                details.cross_idx = i + 1;
                return;
            end
        end
    otherwise
        error('unknown criterion');
end
end