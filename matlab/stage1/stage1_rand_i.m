function k = stage1_rand_i(stream, n)
if isempty(stream)
    k = randi(n);
else
    k = randi(stream, n);
end
end