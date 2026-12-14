function pkg = kappa_lattice_pbc(L, kappa, seed, p_max)
%KAPPA_LATTICE_PBC  Ordered κ-mixed lattice construction (Stage 1).
%
%   Nucleation picks the k-th smallest void index (same as find(~occ)(randi(k))).
%   Frontier removal is swap-with-last (O(1)); frontier order differs from the
%   5e8b627 list-scan implementation, so add_idx changes for kappa>0.

if nargin < 4 || isempty(p_max)
    p_max = 0.995;
end

kappa = max(0, min(1, kappa));
L3 = L^3;
p_cap = stage1_build_p_cap(p_max);
pkg.L = L;
pkg.kappa = kappa;
pkg.seed = seed;
pkg.p_max = p_max;
pkg.p_cap = p_cap;
pkg.L3 = L3;

rng(seed);
target_max = max(1, min(L3, round(p_cap * L3)));

if kappa <= 0
    pkg.mode = 'perm';
    pkg.add_idx = int32(randperm(L3));
    return;
end

pkg.mode = 'seq';
topo = nbr6_pbc_build(L);
nbr = topo.nbr;
fw = fenwick_void_init(L3);
fr = zeros(L3, 1, 'int32');
fr_pos = zeros(L3, 1, 'int32');
n_fr = 0;
order = zeros(target_max, 1, 'int32');
n_add = 0;

while n_add < target_max
    n_void = fenwick_void_count(fw);
    if n_void < 1
        break;
    end

    if n_add == 0
        lin = fenwick_void_kth(fw, randi(n_void));
    elseif rand < (1 - kappa)
        lin = fenwick_void_kth(fw, randi(n_void));
    elseif n_fr > 0
        lin = fr(randi(n_fr));
    else
        lin = fenwick_void_kth(fw, randi(n_void));
    end

    n_add = n_add + 1;
    order(n_add) = int32(lin);
    if fr_pos(lin) > 0
        pos = fr_pos(lin);
        u = fr(n_fr);
        fr(pos) = u;
        fr_pos(u) = pos;
        fr_pos(lin) = 0;
        n_fr = n_fr - 1;
    end
    fw = fenwick_void_add(fw, lin, -1);

    for d = 1:6
        u = double(nbr(lin, d));
        if fr_pos(u) > 0
            continue;
        end
        if ~fenwick_void_is_free(fw, u)
            continue;
        end
        n_fr = n_fr + 1;
        fr(n_fr) = int32(u);
        fr_pos(u) = n_fr;
    end
end

pkg.add_idx = order(1:n_add);
end