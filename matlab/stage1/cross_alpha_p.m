function pc = cross_alpha_p(p_vec, alpha_vec, thr)
%CROSS_ALPHA_P  Linear interpolation where alpha crosses thr (downward).
if nargin < 3
    thr = 0.5;
end
p_vec = p_vec(:);
alpha_vec = alpha_vec(:);
pc = NaN;
s = sign(alpha_vec - thr);
idx = find(diff(s) < 0, 1, 'first');
if isempty(idx)
    return;
end
i = idx;
da = alpha_vec(i + 1) - alpha_vec(i);
if da == 0
    pc = p_vec(i);
else
    pc = p_vec(i) + (thr - alpha_vec(i)) * (p_vec(i + 1) - p_vec(i)) / da;
end
end