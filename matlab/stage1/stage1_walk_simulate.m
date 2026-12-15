function out = stage1_walk_simulate(bw_occ, T, L, NW, WAIT, stream, varargin)
%STAGE1_WALK_SIMULATE  Walk ensemble (moments or legacy full MSD).
p = varargin;
defs = struct('do_assert', false, 't_samples', [], 'tags', [], ...
    'legacy_full_msd', false);
opts = defs;
if ~isempty(p) && islogical(p{1}) && numel(p) == 1
    opts.do_assert = p{1};
else
    opts = stage1_parse_nv(p, defs);
end

void = ~logical(bw_occ);
free_idx = find(void);
N_free = numel(free_idx);
out.nfree = N_free;
out.nfree_frac = N_free / numel(bw_occ);
out.nw_used = min(NW, N_free);
if out.nw_used < 1 || (NW > 1 && out.nw_used < 2)
    out.ok = false;
    return;
end
if isempty(stream)
    rp = free_idx(randperm(N_free, out.nw_used));
else
    perm = randperm(stream, N_free);
    rp = free_idx(perm(1:out.nw_used));
end
[sx, sy, sz] = ind2sub([L, L, L], rp);
starts = [double(sx), double(sy), double(sz)];
if opts.do_assert
    stage1_walk_assert_void(bw_occ, starts);
end

if opts.legacy_full_msd || isempty(opts.t_samples)
    [Y, X] = stage1_rw3d_psp_ensemble(bw_occ, T, L, starts, WAIT, stream);
    if opts.do_assert
        for iw = 1:size(Y, 3)
            stage1_walk_assert_void(bw_occ, Y(:, :, iw));
        end
    end
    nw = size(X, 3);
    msd = zeros(size(X, 1), 1);
    for iw = 1:nw
        d2 = (X(:, 1, iw) - X(1, 1, iw)) .^ 2 + ...
             (X(:, 2, iw) - X(1, 2, iw)) .^ 2 + ...
             (X(:, 3, iw) - X(1, 3, iw)) .^ 2;
        msd = msd + d2;
    end
    out.msd = msd / nw;
    out.ok = true;
    return;
end

tags = opts.tags;
if isempty(tags)
    tags = false(out.nw_used, 1);
else
    tags = logical(tags(:));
    tags = tags(1:out.nw_used);
end
acc = stage1_rw3d_psp_accumulate(bw_occ, T, L, starts, tags, opts.t_samples, WAIT, stream);
out.t_samples = acc.t_samples;
out.sum_r2 = acc.sum_r2;
out.sum_r4 = acc.sum_r4;
out.count = acc.count;
out.ok = true;
end