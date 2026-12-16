function t_samples = stage1_log_sample_times(T, n_tsample)
%STAGE1_LOG_SAMPLE_TIMES  t=0 plus ~n log-spaced integers in [1, T].
if nargin < 2 || isempty(n_tsample)
    n_tsample = 150;
end
T = max(1, round(T));
if n_tsample < 2
    t_samples = unique([0, T]);
    return;
end
lo = max(1, round(log10(1)));
hi = log10(double(T));
if hi <= lo
    t_samples = unique([0, 1:T]);
    return;
end
ts = unique(round(logspace(lo, hi, n_tsample - 1)));
ts = ts(ts >= 1 & ts <= T);
t_samples = unique([0, ts(:)']);
end