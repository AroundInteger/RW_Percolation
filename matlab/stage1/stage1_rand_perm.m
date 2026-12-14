function p = stage1_rand_perm(stream, n)
if isempty(stream)
    p = randperm(n);
else
    p = randperm(stream, n);
end
end