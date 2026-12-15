function p_list = stage1_walk_p_grid(p_centre, varargin)
%STAGE1_WALK_P_GRID  Fine +/-0.06 @ 0.005 plus coarse 0.02 out to +/-0.15.
defs = struct('dp_fine', 0.005, 'half_fine', 0.06, 'half_coarse', 0.15, ...
    'dp_coarse', 0.02, 'p_cap', 0.995, 'p_void_min', 0.02);
o = stage1_parse_nv(varargin, defs);

fine = (p_centre - o.half_fine):o.dp_fine:(p_centre + o.half_fine);
lo = (p_centre - o.half_coarse):o.dp_coarse:(p_centre - o.half_fine - o.dp_fine);
hi = (p_centre + o.half_fine + o.dp_fine):o.dp_coarse:(p_centre + o.half_coarse);
p_list = unique(round([lo, fine, hi] * 1e6) / 1e6);
p_list = p_list(p_list >= 0 & p_list <= min(o.p_cap, 1 - o.p_void_min));
p_list = p_list(:);
end