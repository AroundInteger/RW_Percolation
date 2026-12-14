function tf = torus_wraps_6(mask)
%TORUS_WRAPS_6  True if any 6-connected component of mask wraps the periodic torus.
%
%   Uses unwrapped BFS coordinates: a wrap is detected when the same lattice site
%   is reached with inconsistent unwrap offsets.  This is the topology seen by
%   RW3D_P_SP (periodic moves on the void when mask is void).

L = size(mask, 1);
if ~islogical(mask)
    mask = logical(mask);
end
N = L^3;
if ~any(mask(:))
    return;
end

seen = false(N, 1);
wx = int16(zeros(N, 1));
wy = int16(zeros(N, 1));
wz = int16(zeros(N, 1));
q = zeros(N, 1);
head = 1;
tail = 0;

% 6-neighbour steps: (di,dj,dk), (ox,oy,oz) unwrap delta
dirs = int8([1 0 0 1 0 0; -1 0 0 -1 0 0; 0 1 0 0 1 0; 0 -1 0 0 -1 0; 0 0 1 0 0 1; 0 0 -1 0 0 -1]);

for s = 1:N
    if seen(s) || ~mask(s)
        continue;
    end
  [i, j, k] = ind2sub([L, L, L], s); %#ok<ASGLU>
    seen(s) = true;
    wx(s) = 0; wy(s) = 0; wz(s) = 0;
    tail = tail + 1;
    q(tail) = s;

    while head <= tail
        v = q(head);
        head = head + 1;
        [i, j, k] = ind2sub([L, L, L], v);
        for d = 1:6
            ni = i + dirs(d, 1);
            nj = j + dirs(d, 2);
            nk = k + dirs(d, 3);
            ox = dirs(d, 4);
            oy = dirs(d, 5);
            oz = dirs(d, 6);
            if ni < 1
                ni = L;
                ox = -1;
            elseif ni > L
                ni = 1;
                ox = 1;
            end
            if nj < 1
                nj = L;
                oy = -1;
            elseif nj > L
                nj = 1;
                oy = 1;
            end
            if nk < 1
                nk = L;
                oz = -1;
            elseif nk > L
                nk = 1;
                oz = 1;
            end
            u = sub2ind([L, L, L], ni, nj, nk);
            if ~mask(u)
                continue;
            end
            tx = wx(v) + ox;
            ty = wy(v) + oy;
            tz = wz(v) + oz;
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