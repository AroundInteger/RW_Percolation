function s = stage1_std_nan(x)
x = x(isfinite(x(:)));
if numel(x) < 2
    s = 0;
    return;
end
m = mean(x);
s = sqrt(mean((x - m) .^ 2));
end