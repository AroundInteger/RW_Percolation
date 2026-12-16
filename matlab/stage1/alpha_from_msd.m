function [alpha, r2, fit_lo, fit_hi] = alpha_from_msd(msd, LW, varargin)
%ALPHA_FROM_MSD  Log–log slope of MSD (RW3D_FSS_study default or explicit window).
%
%   [alpha, r2, fit_lo, fit_hi] = alpha_from_msd(msd, LW)
%   [alpha, r2, fit_lo, fit_hi] = alpha_from_msd(msd, fit_lo, fit_hi)

if nargin >= 3
    fit_lo = LW;
    fit_hi = varargin{1};
else
    fit_lo = max(2, round(LW / 100));
    fit_hi = min(numel(msd), round(LW / 10));
end

t = (1:numel(msd))';
tf = log10(t(fit_lo:fit_hi));
mf = log10(max(msd(fit_lo:fit_hi), 1e-12));
ok = isfinite(tf) & isfinite(mf);
if sum(ok) < 5
    alpha = NaN;
    r2 = NaN;
    return;
end
cf = polyfit(tf(ok), mf(ok), 1);
alpha = cf(1);
mpred = polyval(cf, tf(ok));
ssr = sum((mf(ok) - mpred) .^ 2);
sst = sum((mf(ok) - mean(mf(ok))) .^ 2);
r2 = 1 - ssr / max(sst, eps);
end