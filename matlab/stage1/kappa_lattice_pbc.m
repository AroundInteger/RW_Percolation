function pkg = kappa_lattice_pbc(L, kappa, seed, p_max)
%KAPPA_LATTICE_PBC  Ordered κ-mixed lattice construction (Stage 1).
%
%   pkg = kappa_lattice_pbc(L, kappa, seed, p_max)
%
%   Stores a fixed addition order on the L×L×L torus.  Occupation at density p is the
%   prefix of the first round(p·L³) sites — independent of any p-grid spacing.
%
%   Stage 1 κ rule (see matlab/stage1/README.md):
%     κ=0 : uniform random fill (permutation).
%     κ=1 : one seed + 6N frontier growth with periodic boundaries.
%     else: each new site nucleates with probability (1−κ), else random frontier site.
%
%   Legacy paper code: generate_kappa_mixed_lattice.m (open frontier, batch growth).

if nargin < 4 || isempty(p_max)
    p_max = 0.995;
end

kappa = max(0, min(1, kappa));
L3 = L^3;
pkg.L = L;
pkg.kappa = kappa;
pkg.seed = seed;
pkg.p_max = p_max;
pkg.L3 = L3;

rng(seed);
target_max = max(1, min(L3, round(p_max * L3)));

if kappa <= 0
    pkg.mode = 'perm';
    pkg.add_idx = randperm(L3, target_max);
    return;
end

pkg.mode = 'seq';
occ = false(L, L, L);
order = zeros(target_max, 1, 'int32');
n = 0;

while n < target_max
    if n == 0
        lin = randi(L3);
    elseif rand < (1 - kappa)
        void_lin = find(~occ(:));
        if isempty(void_lin)
            break;
        end
        lin = void_lin(randi(numel(void_lin)));
    else
        fr = frontier6_pbc(occ);
        if isempty(fr)
            void_lin = find(~occ(:));
            if isempty(void_lin)
                break;
            end
            lin = void_lin(randi(numel(void_lin)));
        else
            lin = fr(randi(numel(fr)));
        end
    end
    occ(lin) = true;
    n = n + 1;
    order(n) = int32(lin);
end

pkg.add_idx = order(1:n);
end