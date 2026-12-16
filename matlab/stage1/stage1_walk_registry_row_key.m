function k = stage1_walk_registry_row_key(L, kappa, replica, p, NW, T_sim, wait, n_tsample, tag_mode)
if nargin < 9
    tag_mode = 'class3';
end
if nargin < 8
    n_tsample = 150;
end
if nargin < 7
    wait = [20, 5];
end
if nargin < 6
    T_sim = 0;
end
if nargin < 5
    NW = 0;
end
w = wait(:)';
k = sprintf(['L=%d|kappa=%.17g|replica=%d|p=%.17g|NW=%d|T=%d|' ...
    'w=%.6g,%.6g|nts=%d|tag=%s'], L, kappa, replica, p, NW, round(T_sim), ...
    w(1), w(min(2, numel(w))), round(n_tsample), tag_mode);
end