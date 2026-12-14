function fw = fenwick_void_add(fw, i, delta)
i = int32(i);
delta = int32(delta);
n = int32(fw.n);
while i <= n
    fw.bit(i) = fw.bit(i) + delta;
    i = i + bitand(i, -i);
end
end