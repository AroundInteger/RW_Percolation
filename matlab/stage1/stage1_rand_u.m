function r = stage1_rand_u(stream)
if isempty(stream)
    r = rand;
else
    r = rand(stream);
end
end