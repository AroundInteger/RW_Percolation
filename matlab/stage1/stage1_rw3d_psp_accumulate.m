function out = stage1_rw3d_psp_accumulate(bw_occ, T, L, starts, tags, t_samples, WAIT, stream, dir_chunk)
%STAGE1_RW3D_PSP_ACCUMULATE  Log-sampled MSD moments; O(NW) walker state.
%
%   Move directions are drawn in time chunks (default 1e6 steps) as uint8
%   arrays of size (chunk_len x NW), not T-by-NW double. Within a chunk,
%   directions use the same RandStream order as rand(stream, chunk_len, NW)
%   (column-major). Waits (stage1_norm_wait) run inside the time loop.
%
%   For T <= dir_chunk (one chunk), stream use matches the pre-chunked code:
%   all chunk direction uniforms first, then wait normals during the loop —
%   bit-identical to building rmat = ceil(rand(stream,T,NW)*6) upfront.
%
%   For T > dir_chunk, waits are interleaved between chunks (statistically
%   equivalent; not bit-identical to a single upfront rmat). Optional 9th
%   argument dir_chunk overrides chunk length (tests).

if nargin < 9 || isempty(dir_chunk)
    dir_chunk = 1e6;
end
dir_chunk = max(1, round(dir_chunk));

starts = reshape(starts, [], 3);
NW = size(starts, 1);
if ~islogical(bw_occ)
    bw_occ = logical(bw_occ);
end
blind = abs(WAIT(1)) < 1e-12 && abs(WAIT(2)) < 1e-12;
wt = WAIT(:)';

Yx = double(starts(:, 1)); Yy = double(starts(:, 2)); Yz = double(starts(:, 3));
Xx = Yx; Xy = Yy; Xz = Yz;
flg = false(NW, 1);
spc = zeros(NW, 1);
WT = ones(NW, 1);
tags = logical(tags(:));

ns = numel(t_samples);
sum_r2 = zeros(3, ns);
sum_r4 = zeros(3, ns);
cnt = zeros(3, ns);
ix_s = 1;
if ns >= 1 && t_samples(1) == 0
    ix_s = sample_moments(ix_s);
end

t_base = 1;
while t_base <= T
    t_end = min(T, t_base + dir_chunk - 1);
    nrows = t_end - t_base + 1;
    rchunk = zeros(nrows, NW, 'uint8');
    for j = 1:NW
        if isempty(stream)
            u = rand(nrows, 1);
        else
            u = rand(stream, nrows, 1);
        end
        rchunk(:, j) = uint8(ceil(u * 6));
    end
    for ii = max(2, t_base):t_end
        was_flg = flg;
        active = ~was_flg;
        loc = ii - t_base + 1;
        di = double(rchunk(loc, :)).';

        xn = Yx; yn = Yy; zn = Yz;
        xp = Xx; yp = Xy; zp = Xz;
        xn2 = xn; yn2 = yn; zn2 = zn;
        xp2 = xp; yp2 = yp; zp2 = zp;

        m = active & (di == 1); xn2(m) = xn(m) + 1; xp2(m) = xp(m) + 1;
        m = active & (di == 2); yn2(m) = yn(m) + 1; yp2(m) = yp(m) + 1;
        m = active & (di == 3); zn2(m) = zn(m) + 1; zp2(m) = zp(m) + 1;
        m = active & (di == 4); xn2(m) = xn(m) - 1; xp2(m) = xp(m) - 1;
        m = active & (di == 5); yn2(m) = yn(m) - 1; yp2(m) = yp(m) - 1;
        m = active & (di == 6); zn2(m) = zn(m) - 1; zp2(m) = zp(m) - 1;

        xn2 = mod(xn2 - 1, L) + 1;
        yn2 = mod(yn2 - 1, L) + 1;
        zn2 = mod(zn2 - 1, L) + 1;

        lin = sub2ind([L, L, L], xn2, yn2, zn2);
        blocked = active & bw_occ(lin);
        moved = active & ~blocked;

        Yx = xn; Yy = yn; Yz = zn;
        Xx = xp; Xy = yp; Xz = zp;
        Yx(moved) = xn2(moved); Yy(moved) = yn2(moved); Yz(moved) = zn2(moved);
        Xx(moved) = xp2(moved); Xy(moved) = yp2(moved); Xz(moved) = zp2(moved);

        if any(blocked) && ~blind
            flg(blocked) = true;
            spc(blocked) = 0;
            for jb = find(blocked).'
                WT(jb) = ceil(abs(stage1_norm_wait(stream, wt(1), wt(2))));
            end
        end

        still = was_flg & ~blocked;
        if any(still)
            spc(still) = spc(still) + 1;
            done = still & (spc > WT);
            flg(done) = false;
            spc(done) = 0;
        end

        while ix_s <= ns && t_samples(ix_s) == ii
            ix_s = sample_moments(ix_s);
        end
    end
    t_base = t_end + 1;
end

out.sum_r2 = sum_r2;
out.sum_r4 = sum_r4;
out.count = cnt;
out.t_samples = t_samples;
out.NW = NW;
out.dir_chunk = dir_chunk;

    function ix_next = sample_moments(ix_now)
        if ix_now > ns
            ix_next = ix_now;
            return;
        end
        r2 = (Xx - starts(:, 1)) .^ 2 + (Xy - starts(:, 2)) .^ 2 + (Xz - starts(:, 3)) .^ 2;
        r4 = r2 .^ 2;
        add_class(1, true(NW, 1), ix_now, r2, r4);
        add_class(2, tags, ix_now, r2, r4);
        add_class(3, ~tags, ix_now, r2, r4);
        ix_next = ix_now + 1;
    end

    function add_class(c, mask, col, r2, r4)
        m = mask(:) & isfinite(r2);
        sum_r2(c, col) = sum(r2(m));
        sum_r4(c, col) = sum(r4(m));
        cnt(c, col) = sum(m);
    end
end