function p_c = threshold_from_nested(p_grid, flag, direction)
%THRESHOLD_FROM_NESTED  Threshold p from nested monotone boolean flags along p_grid.
%
%   direction 'up'   : flag goes false -> true (occupied wraps).
%   direction 'down' : flag goes true -> false (void loses wrap / span).

if nargin < 3
    direction = 'up';
end

switch direction
    case 'up'
        p_c = threshold_bisect_grid(p_grid, flag, 'wrap_up');
    case 'down'
        p_c = threshold_bisect_grid(p_grid, flag, 'wrap_down');
    otherwise
        error('direction must be up or down');
end
end