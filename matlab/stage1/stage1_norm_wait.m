function w = stage1_norm_wait(stream, mu, sigma)
if isempty(stream)
    w = mu + sigma * randn;
else
    w = mu + sigma * randn(stream);
end
end