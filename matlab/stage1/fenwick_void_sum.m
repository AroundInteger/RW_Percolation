function s = fenwick_void_sum(fw, i)
i = int32(i);
s = int32(0);
while i > 0
    s = s + fw.bit(i);
    i = i - bitand(i, -i);
end
end