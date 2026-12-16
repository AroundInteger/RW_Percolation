function CC = cc6_open(mask)
%CC6_OPEN  6-connectivity component labels (open boundaries).
L = size(mask, 1);
mask = mask(:);
N = L^3;
lab = zeros(N, 1, 'int32');
comp = int32(0);
for idx = 1:N
    if mask(idx) && lab(idx) == 0
        comp = comp + 1;
        stack = idx;
        lab(idx) = comp;
        while ~isempty(stack)
            v = stack(end);
            stack(end) = [];
            [i, j, k] = ind2sub([L, L, L], v);
            nbrs = [i+1 j k; i-1 j k; i j+1 k; i j-1 k; i j k+1; i j k-1];
            for r = 1:6
                ni = nbrs(r, 1);
                nj = nbrs(r, 2);
                nk = nbrs(r, 3);
                if ni < 1 || ni > L || nj < 1 || nj > L || nk < 1 || nk > L
                    continue;
                end
                u = sub2ind([L, L, L], ni, nj, nk);
                if mask(u) && lab(u) == 0
                    lab(u) = comp;
                    stack(end+1) = u; %#ok<AGROW>
                end
            end
        end
    end
end
CC = reshape(lab, [L, L, L]);
end