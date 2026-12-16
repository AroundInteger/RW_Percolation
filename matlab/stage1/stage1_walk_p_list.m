function p_list = stage1_walk_p_list(pc, opts)
%STAGE1_WALK_P_LIST  Explicit p_list or window+step+anchor offsets about pc.
if isfield(opts, 'p_list') && ~isempty(opts.p_list)
    p_list = unique(opts.p_list(:));
    return;
end
p_cap = 0.995;
p_void_min = 0.02;
if isfield(opts, 'p_cap')
    p_cap = opts.p_cap;
end
if isfield(opts, 'p_void_min')
    p_void_min = opts.p_void_min;
end
pw = 0.06;
ps = 0.005;
if isfield(opts, 'p_window')
    pw = opts.p_window;
end
if isfield(opts, 'p_step')
    ps = opts.p_step;
end
fine = (pc - pw):ps:(pc + pw);
anchors = [];
if isfield(opts, 'p_anchor_offsets') && ~isempty(opts.p_anchor_offsets)
    anchors = pc + opts.p_anchor_offsets(:);
end
p_list = unique(round([fine(:); anchors] * 1e6) / 1e6);
p_list = p_list(p_list >= 0 & p_list <= min(p_cap, 1 - p_void_min));
p_list = p_list(:);
end