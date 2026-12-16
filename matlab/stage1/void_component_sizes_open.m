function sz = void_component_sizes_open(void_mask)
%VOID_COMPONENT_SIZES_OPEN  Sorted 6-connected void cluster sizes (open boundaries).
CC = cc6_open(void_mask);
sz = [];
for lab = reshape(unique(CC), 1, [])
    if lab == 0
        continue;
    end
    sz(end+1) = nnz(CC == lab); %#ok<AGROW>
end
sz = sort(sz, 'descend');
end