function idx = fenwick_void_kth(fw, k)
k = int32(k);
lo = int32(1);
hi = int32(fw.n);
while lo < hi
    mid = bitshift(lo + hi, -1);
    if fenwick_void_sum(fw, mid) < k
        lo = mid + 1;
    else
        hi = mid;
    end
end
idx = double(lo);
end