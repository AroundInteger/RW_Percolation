function seed = stage1_lattice_seed(L, replica)
%STAGE1_LATTICE_SEED  Deterministic lattice RNG seed (CRN across kappa).
%
%   The seed depends only on (L, replica), not on kappa, so nested prefixes at
%   a fixed (L, replica) share random draws until kappa changes growth branches.
%
%   Formula (documented for FSS registry):
%     seed = 1_000_000 * replica + L
%
%   replica >= 1, L a positive integer (e.g. 50, 100, 200, 400).

if replica < 1 || L < 1
    error('stage1:seed', 'replica and L must be positive integers');
end
seed = double(1000000 * uint64(replica) + uint64(L));
end