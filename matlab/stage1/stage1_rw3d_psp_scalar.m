function [Y, X] = stage1_rw3d_psp_scalar(bw_occ, LW, L, xyz0, WAIT, stream, dir_chunk)
%STAGE1_RW3D_PSP_SCALAR  Same dynamics as RW3D_P_SP; bw_occ is OCCUPIED (move on ~bw).
%
%   Direction uniforms are drawn in chunks (default 1e6) as uint8-equivalent
%   ceil(u*6), matching rand(stream, LW, 1) stream order. Optional 7th argument
%   dir_chunk overrides chunk size.

if nargin < 6
    stream = [];
end
if nargin < 7 || isempty(dir_chunk)
    dir_chunk = 1e6;
end
dir_chunk = max(1, round(dir_chunk));

r = zeros(LW, 1);
pos = 1;
while pos <= LW
    n = min(dir_chunk, LW - pos + 1);
    if isempty(stream)
        r(pos:pos + n - 1) = ceil(rand(n, 1) * 6);
    else
        r(pos:pos + n - 1) = ceil(rand(stream, n, 1) * 6);
    end
    pos = pos + n;
end

Y = zeros(LW, 3);
Y(1, :) = xyz0;
X = Y;
flg = 0;
spc = 0;
wt = WAIT(:)';
blind = (numel(wt) >= 2) && abs(wt(1)) < 1e-12 && abs(wt(2)) < 1e-12;

for ii = 2:LW
    xyz0 = Y(ii - 1, :);
    xn = xyz0(1); yn = xyz0(2); zn = xyz0(3);
    xyzp0 = X(ii - 1, :);
    xp = xyzp0(1); yp = xyzp0(2); zp = xyzp0(3);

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

        if ~bw_occ(xn, yn, zn)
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