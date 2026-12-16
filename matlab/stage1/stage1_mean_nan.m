function m = stage1_mean_nan(x)
x = x(:);
x = x(isfinite(x));
if isempty(x)
    m = NaN;
else
    m = mean(x);
end
end