function tf = torus_wraps_6(mask, topo)
%TORUS_WRAPS_6  True if any 6-connected component of mask wraps the periodic torus.
%
%   topo = nbr6_pbc_build(L) is optional (recommended for repeated calls at fixed L).

tf = false;
L = size(mask, 1);
if ~islogical(mask)
    mask = logical(mask);
end
mask = mask(:);
N = L^3;
if numel(mask) ~= N
    error('mask must be L x L x L');
end
if ~any(mask)
    return;
end
if all(mask)
    tf = true;
    return;
end

if nargin < 2 || isempty(topo)
    topo = nbr6_pbc_build(L);
end
nbr = topo.nbr;
ox = topo.ox;
oy = topo.oy;
oz = topo.oz;

seen = false(N, 1);
wx = int32(zeros(N, 1));
wy = int32(zeros(N, 1));
wz = int32(zeros(N, 1));
q = zeros(N, 1, 'int32');
head = 1;
tail = 0;

for s = 1:N
    if seen(s) || ~mask(s)
        continue;
    end
    seen(s) = true;
    wx(s) = 0;
    wy(s) = 0;
    wz(s) = 0;
    tail = tail + 1;
    q(tail) = s;

    while head <= tail
        v = q(head);
        head = head + 1;
        tx0 = wx(v);
        ty0 = wy(v);
        tz0 = wz(v);
        for d = 1:6
            u = nbr(v, d);
            if ~mask(u)
                continue;
            end
            tx = tx0 + int32(ox(v, d));
            ty = ty0 + int32(oy(v, d));
            tz = tz0 + int32(oz(v, d));
            if ~seen(u)
                seen(u) = true;
                wx(u) = tx;
                wy(u) = ty;
                wz(u) = tz;
                tail = tail + 1;
                q(tail) = u;
            elseif wx(u) ~= tx || wy(u) ~= ty || wz(u) ~= tz
                tf = true;
                return;
            end
        end
    end
end

tf = false;
end