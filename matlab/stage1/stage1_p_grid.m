function [p_all, is_meas] = stage1_p_grid(win_lo, win_hi, dp_fine, dp_coarse)
%STAGE1_P_GRID  Cumulative build grid matching RW3D_FSS_study coarse pre + fine window.
if nargin < 3 || isempty(dp_fine)
    dp_fine = 0.005;
end
if nargin < 4 || isempty(dp_coarse)
    dp_coarse = 0.10;
end
p_pre = 0:dp_coarse:(win_lo - dp_coarse);
p_meas = win_lo:dp_fine:win_hi;
p_all = unique(round([p_pre, p_meas] * 1e6) / 1e6);
is_meas = ismember(round(p_all * 1e6) / 1e6, round(p_meas * 1e6) / 1e6);
end