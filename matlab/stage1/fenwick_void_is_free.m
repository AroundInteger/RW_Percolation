function tf = fenwick_void_is_free(fw, i)
if i < 1
    tf = false;
    return;
end
s1 = fenwick_void_sum(fw, i);
s0 = fenwick_void_sum(fw, i - 1);
tf = (s1 - s0) > 0;
end