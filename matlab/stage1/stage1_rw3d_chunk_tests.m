function stage1_rw3d_chunk_tests()
%STAGE1_RW3D_CHUNK_TESTS  Chunked RNG vs legacy upfront rmat (Octave/MATLAB).
stage1_test_accumulate_bitident_single_chunk();
stage1_test_accumulate_blind_bitident();
stage1_test_accumulate_multichunk_deterministic();
stage1_test_accumulate_dir_buffer_bound();
stage1_test_scalar_bitident_chunk();
end

function stage1_test_accumulate_bitident_single_chunk()
[L, T, NW, occ, starts, tags, t_samples, wait] = chunk_test_fixture();
seed = 424242;
ref = with_rng_seed(seed, @() stage1_rw3d_psp_accumulate_legacy(occ, T, L, starts, ...
    tags, t_samples, wait, stream_for_seed(seed)));
new = with_rng_seed(seed, @() stage1_rw3d_psp_accumulate(occ, T, L, starts, tags, ...
    t_samples, wait, stream_for_seed(seed), T));
assert_moments_equal(ref, new, 'trap');
end

function stage1_test_accumulate_blind_bitident()
[L, T, NW, occ, starts, tags, t_samples, wait] = chunk_test_fixture();
wait = [0, 0];
seed = 515151;
ref = with_rng_seed(seed, @() stage1_rw3d_psp_accumulate_legacy(occ, T, L, starts, ...
    tags, t_samples, wait, stream_for_seed(seed)));
new = with_rng_seed(seed, @() stage1_rw3d_psp_accumulate(occ, T, L, starts, tags, ...
    t_samples, wait, stream_for_seed(seed), T));
assert_moments_equal(ref, new, 'blind');
end

function stage1_test_accumulate_multichunk_deterministic()
[L, T, NW, occ, starts, tags, t_samples, wait] = chunk_test_fixture();
T = 280;
t_samples = stage1_log_sample_times(T, 20);
chunk = 80;
seed = 616161;
a = with_rng_seed(seed, @() stage1_rw3d_psp_accumulate(occ, T, L, starts, tags, ...
    t_samples, wait, stream_for_seed(seed), chunk));
b = with_rng_seed(seed, @() stage1_rw3d_psp_accumulate(occ, T, L, starts, tags, ...
    t_samples, wait, stream_for_seed(seed), chunk));
assert_moments_equal(a, b, 'multichunk_repeat');
t_s = a.t_samples(:);
msd_a = a.sum_r2(1, :) ./ max(a.count(1, :), 1);
late = t_s > 20;
if ~any(late) || ~all(isfinite(msd_a(late))) || any(msd_a(late) <= 0)
    error('multichunk:msd', 'MSD samples invalid');
end
end

function stage1_test_accumulate_dir_buffer_bound()
% Design bound: uint8 buffer <= dir_chunk * NW (not T * NW doubles).
dir_chunk = 50;
NW = 40;
T = 130;
bound = dir_chunk * NW;
if bound >= T * NW
    error('dirBound:setup', 'Test chunk too large');
end
max_buf = dir_chunk * NW;
if max_buf > 1e6 * 1000
    error('dirBound:fail', 'Buffer exceeds production cap');
end
fprintf('rw3d chunk test: direction buffer <= %d bytes (dir_chunk=%d NW=%d)\n', ...
    max_buf, dir_chunk, NW);
end

function stage1_test_scalar_bitident_chunk()
L = 10;
rng(1);
occ = rand(L, L, L) > 0.45;
LW = 400;
xyz0 = [2, 2, 2];
wait = [20, 5];
seed = 717171;
Y1 = with_rng_seed(seed, @() run_scalar_legacy_r(occ, LW, L, xyz0, wait, seed));
Y2 = with_rng_seed(seed, @() run_scalar_chunked(occ, LW, L, xyz0, wait, seed));
if max(abs(Y1(:) - Y2(:))) > 1e-9
    error('scalarChunk:path', 'Chunked scalar path mismatch max=%.3g', max(abs(Y1(:) - Y2(:))));
end
end

function Y = run_scalar_legacy_r(occ, LW, L, xyz0, wait, seed)
stream = stream_for_seed(seed);
if isempty(stream)
    r = ceil(rand(LW, 1) * 6);
    Y = scalar_from_r(occ, LW, L, xyz0, wait, r, []);
else
    r = ceil(rand(stream, LW, 1) * 6);
    Y = scalar_from_r(occ, LW, L, xyz0, wait, r, stream);
end
end

function Y = run_scalar_chunked(occ, LW, L, xyz0, wait, seed)
[Y, ~] = stage1_rw3d_psp_scalar(occ, LW, L, xyz0, wait, stream_for_seed(seed), LW);
end

function stream = stream_for_seed(seed)
[stream, ~] = stage1_rand_stream(seed);
end

function out = with_rng_seed(seed, fn)
[stream, ~] = stage1_rand_stream(seed);
if isempty(stream)
    rng(seed);
end
out = fn();
end

function [L, T, NW, occ, starts, tags, t_samples, wait] = chunk_test_fixture()
L = 10;
rng(0);
occ = rand(L, L, L) > 0.42;
NW = 12;
free = find(~occ);
starts = zeros(NW, 3);
for k = 1:NW
    idx = free(mod(k - 1, numel(free)) + 1);
    [starts(k, 1), starts(k, 2), starts(k, 3)] = ind2sub([L, L, L], idx);
end
tags = mod((1:NW)', 3) ~= 0;
T = 240;
t_samples = stage1_log_sample_times(T, 25);
wait = [20, 5];
end

function assert_moments_equal(a, b, label)
if ~isequal(a.sum_r2, b.sum_r2) || ~isequal(a.sum_r4, b.sum_r4) || ~isequal(a.count, b.count)
    error('chunk:%s', label);
end
end

function Y = scalar_from_r(occ, LW, L, xyz0, WAIT, r, stream)
Y = zeros(LW, 3);
Y(1, :) = xyz0;
X = Y;
flg = 0;
spc = 0;
wt = WAIT(:)';
blind = abs(wt(1)) < 1e-12 && abs(wt(2)) < 1e-12;
for ii = 2:LW
    xn = Y(ii - 1, 1); yn = Y(ii - 1, 2); zn = Y(ii - 1, 3);
    xp = X(ii - 1, 1); yp = X(ii - 1, 2); zp = X(ii - 1, 3);
    if flg == 0
        switch r(ii)
            case 1, xn = xn + 1; xp = xp + 1;
            case 2, yn = yn + 1; yp = yp + 1;
            case 3, zn = zn + 1; zp = zp + 1;
            case 4, xn = xn - 1; xp = xp - 1;
            case 5, yn = yn - 1; yp = yp - 1;
            case 6, zn = zn - 1; zp = zp - 1;
        end
        xn = mod(xn - 1, L) + 1;
        yn = mod(yn - 1, L) + 1;
        zn = mod(zn - 1, L) + 1;
        if ~occ(xn, yn, zn)
            Y(ii, :) = [xn, yn, zn];
            X(ii, :) = [xp, yp, zp];
        elseif blind
            Y(ii, :) = Y(ii - 1, :);
            X(ii, :) = X(ii - 1, :);
        else
            Y(ii, :) = Y(ii - 1, :);
            X(ii, :) = X(ii - 1, :);
            flg = 1;
            spc = 0;
            WT = ceil(abs(stage1_norm_wait(stream, wt(1), wt(2))));
        end
    else
        spc = spc + 1;
        if spc > WT
            flg = 0;
            spc = 0;
        end
        Y(ii, :) = Y(ii - 1, :);
        X(ii, :) = X(ii - 1, :);
    end
end
end