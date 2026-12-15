function info = stage1_void_cluster_info(void, topo)
%STAGE1_VOID_CLUSTER_INFO  Torus void clusters and wrap flags per cluster.
void = void(:);
if nargin < 2 || isempty(topo)
    L = round(numel(void)^(1/3));
    topo = nbr6_pbc_build(L);
else
    L = topo.L;
end
nbr = topo.nbr;
N = numel(void);
labels = zeros(N, 1, 'int32');
if ~any(void)
    info = empty_info(L);
    return;
end
seen = false(N, 1);
q = zeros(N, 1, 'int32');
cid = 0;
for s = 1:N
    if ~void(s) || seen(s)
        continue;
    end
    cid = cid + 1;
    head = 1;
    tail = 1;
    q(tail) = int32(s);
    seen(s) = true;
    labels(s) = cid;
    while head <= tail
        v = q(head);
        head = head + 1;
        for d = 1:6
            u = nbr(v, d);
            if void(u) && ~seen(u)
                seen(u) = true;
                tail = tail + 1;
                q(tail) = u;
                labels(u) = cid;
            end
        end
    end
end

wraps = false(cid, 1);
sizes = zeros(cid, 1);
void3 = reshape(void, L, L, L);
for k = 1:cid
    mk = void3 & (reshape(labels == k, L, L, L));
    sizes(k) = nnz(mk);
    wraps(k) = torus_wraps_6(mk, topo);
end

site_wrap = false(N, 1);
for k = 1:cid
    if wraps(k)
        site_wrap(labels == k) = true;
    end
end

info.L = L;
info.labels = reshape(labels, L, L, L);
info.cluster_id = labels;
info.n_cluster = cid;
info.cluster_wraps = wraps;
info.cluster_sizes = sizes;
info.site_on_wrapping_cluster = reshape(site_wrap, L, L, L);
info.P_inf = nnz(void & site_wrap) / nnz(void);
info.void_frac = nnz(void) / N;
end

function info = empty_info(L)
info.L = L;
info.labels = zeros(L, L, L, 'int32');
info.cluster_id = zeros(L^3, 1, 'int32');
info.n_cluster = 0;
info.cluster_wraps = false(0, 1);
info.cluster_sizes = zeros(0, 1);
info.site_on_wrapping_cluster = false(L, L, L);
info.P_inf = 0;
info.void_frac = 0;
end