function info = stage1_void_cluster_info(void, topo)
%STAGE1_VOID_CLUSTER_INFO  Torus void clusters and wrap flags per cluster.
%   Single O(N) BFS with per-site winding offsets (same criterion as torus_wraps_6).
void = logical(void(:));
if nargin < 2 || isempty(topo)
    L = round(numel(void)^(1/3));
    topo = nbr6_pbc_build(L);
else
    L = topo.L;
end
nbr = topo.nbr;
ox_t = topo.ox;
oy_t = topo.oy;
oz_t = topo.oz;
N = numel(void);
if ~any(void)
    info = empty_info(L);
    return;
end

labels = zeros(N, 1, 'int32');
wx = int32(zeros(N, 1));
wy = int32(zeros(N, 1));
wz = int32(zeros(N, 1));
seen = false(N, 1);
q = zeros(N, 1, 'int32');
cid = 0;
cluster_wraps = false(0, 1);

for s = 1:N
    if ~void(s) || seen(s)
        continue;
    end
    cid = cid + 1;
    cluster_wraps(cid, 1) = false;
    head = 1;
    tail = 1;
    q(1) = int32(s);
    seen(s) = true;
    labels(s) = cid;
    wx(s) = 0;
    wy(s) = 0;
    wz(s) = 0;
    while head <= tail
        v = q(head);
        head = head + 1;
        tx0 = wx(v);
        ty0 = wy(v);
        tz0 = wz(v);
        for d = 1:6
            u = nbr(v, d);
            if ~void(u)
                continue;
            end
            tx = tx0 + int32(ox_t(v, d));
            ty = ty0 + int32(oy_t(v, d));
            tz = tz0 + int32(oz_t(v, d));
            if ~seen(u)
                seen(u) = true;
                labels(u) = cid;
                wx(u) = tx;
                wy(u) = ty;
                wz(u) = tz;
                tail = tail + 1;
                q(tail) = u;
            elseif wx(u) ~= tx || wy(u) ~= ty || wz(u) ~= tz
                cluster_wraps(cid) = true;
            end
        end
    end
end

if cid > 0
    sizes = accumarray(labels(void), 1, [cid, 1]);
else
    sizes = zeros(0, 1);
end

site_wrap = false(N, 1);
m = labels > 0;
site_wrap(m) = cluster_wraps(labels(m));

info.L = L;
info.labels = reshape(labels, L, L, L);
info.cluster_id = labels;
info.n_cluster = cid;
info.cluster_wraps = cluster_wraps;
info.cluster_sizes = sizes;
info.site_on_wrapping_cluster = reshape(site_wrap, L, L, L);
vcount = nnz(void);
info.P_inf = nnz(void & site_wrap) / max(vcount, 1);
info.void_frac = vcount / N;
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