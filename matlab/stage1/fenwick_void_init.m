function fw = fenwick_void_init(n)
fw.n = n;
fw.bit = zeros(n + 1, 1, 'int32');
for i = 1:n
    fw = fenwick_void_add(fw, i, 1);
end
end