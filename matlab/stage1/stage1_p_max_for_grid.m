function p_max = stage1_p_max_for_grid(p_grid, L, cap)
%STAGE1_P_MAX_FOR_GRID  p_max that covers every p on p_grid (one-site margin).
if nargin < 3 || isempty(cap)
    cap = 0.9995;
end
p_grid = p_grid(:);
p_max = max(p_grid) + 1 / L^3;
p_max = min(cap, p_max);
end