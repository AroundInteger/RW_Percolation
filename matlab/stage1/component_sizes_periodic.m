function sz = component_sizes_periodic(mask, topo)
%COMPONENT_SIZES_PERIODIC  Sorted sizes of 6-connected components on the torus.
mask = mask(:);
if nargin < 2 || isempty(topo)
    topo = nbr6_pbc_build(round(numel(mask)^(1/3)));
end
nbr = topo.nbr;
N = numel(mask);
if ~any(mask)
    sz = [];
    return;
end
seen = false(N, 1);
sizes = zeros(N, 1);
n_comp = 0;
q = zeros(N, 1, 'int32');
for s = 1:N
    if ~mask(s) || seen(s)
        continue;
    end
    n_comp = n_comp + 1;
    cnt = 0;
    head = 1;
    tail = 1;
    q(tail) = s;
    seen(s) = true;
    while head <= tail
        v = q(head);
        head = head + 1;
        cnt = cnt + 1;
        for d = 1:6
            u = nbr(v, d);
            if mask(u) && ~seen(u)
                seen(u) = true;
                tail = tail + 1;
                q(tail) = u;
            end
        end
    end
    sizes(n_comp) = cnt;
end
sz = sort(sizes(1:n_comp), 'descend');
end