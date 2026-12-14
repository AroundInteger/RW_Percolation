function k = fenwick_void_count(fw)
k = double(fenwick_void_sum(fw, fw.n));
end