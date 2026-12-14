function pkg = kappa_lattice_pbc(L, kappa, seed, p_max)
%KAPPA_LATTICE_PBC  Ordered κ-mixed lattice construction (Stage 1).
%
%   Always builds the full addition order to stage1_build_p_cap(p_max) so prefixes
%   are identical for the same (L, kappa, seed) regardless of a lower requested p_max.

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
occ = false(L3, 1);
on_fr = false(L3, 1);
fr = zeros(L3, 1, 'int32');
n_fr = 0;
order = zeros(target_max, 1, 'int32');
n_add = 0;

while n_add < target_max
    if n_add == 0
        lin = randi(L3);
    elseif rand < (1 - kappa)
        void_lin = find(~occ);
        if isempty(void_lin)
            break;
        end
        lin = void_lin(randi(numel(void_lin)));
    elseif n_fr > 0
        lin = fr(randi(n_fr));
    else
        void_lin = find(~occ);
        if isempty(void_lin)
            break;
        end
        lin = void_lin(randi(numel(void_lin)));
    end

    n_add = n_add + 1;
    order(n_add) = int32(lin);
    occ(lin) = true;
    if on_fr(lin)
        on_fr(lin) = false;
        pos = find(fr(1:n_fr) == lin, 1);
        if ~isempty(pos)
            fr(pos) = fr(n_fr);
            n_fr = n_fr - 1;
        end
    end
    for d = 1:6
        u = nbr(lin, d);
        if ~occ(u) && ~on_fr(u)
            on_fr(u) = true;
            n_fr = n_fr + 1;
            fr(n_fr) = u;
        end
    end
end

pkg.add_idx = order(1:n_add);
end