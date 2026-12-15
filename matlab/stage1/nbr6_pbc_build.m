function topo = nbr6_pbc_build(L)
%NBR6_PBC_BUILD  Precomputed 6-neighbour tables on the L^3 torus (cached per L).

persistent cache
if isempty(cache)
    cache = struct('L', {}, 'topo', {});
end
hit = find([cache.L] == L, 1);
if ~isempty(hit)
    topo = cache(hit).topo;
    return;
end

N = L^3;
[i, j, k] = ind2sub([L, L, L], (1:N)');

ip = i + 1; im = i - 1; jp = j + 1; jm = j - 1; kp = k + 1; km = k - 1;
oxp = int8(ip > L); ip(ip > L) = 1;
oxm = int8(im < 1); im(im < 1) = L;
oyp = int8(jp > L); jp(jp > L) = 1;
oym = int8(jm < 1); jm(jm < 1) = L;
ozp = int8(kp > L); kp(kp > L) = 1;
ozm = int8(km < 1); km(km < 1) = L;
oxp(oxp > 0) = 1; oxm(oxm > 0) = -1;
oyp(oyp > 0) = 1; oym(oym > 0) = -1;
ozp(ozp > 0) = 1; ozm(ozm > 0) = -1;

nbr = zeros(N, 6, 'int32');
z = zeros(N, 1, 'int8');
nbr(:, 1) = int32(sub2ind([L, L, L], ip, j, k));
nbr(:, 2) = int32(sub2ind([L, L, L], im, j, k));
ox = [oxp, oxm, z, z, z, z];
clear ip im oxp oxm;
nbr(:, 3) = int32(sub2ind([L, L, L], i, jp, k));
nbr(:, 4) = int32(sub2ind([L, L, L], i, jm, k));
oy = [z, z, oyp, oym, z, z];
clear jp jm oyp oym;
nbr(:, 5) = int32(sub2ind([L, L, L], i, j, kp));
nbr(:, 6) = int32(sub2ind([L, L, L], i, j, km));
oz = [z, z, z, z, ozp, ozm];
clear kp km ozp ozm i j k z;

topo = struct('L', L, 'nbr', nbr, 'ox', ox, 'oy', oy, 'oz', oz);
clear nbr ox oy oz;
cache(end + 1) = struct('L', L, 'topo', topo); %#ok<AGROW>
end