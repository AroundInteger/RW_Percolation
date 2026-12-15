function stream = stage1_walk_stream(lattice_seed, p_index)
%STAGE1_WALK_STREAM  Ensemble RNG for one (lattice seed, p grid index).
seed32 = mod(double(lattice_seed) + 1000003 * double(p_index), 2^32 - 1);
if seed32 < 1
    seed32 = 1;
end
[stream, ~] = stage1_rand_stream(seed32);
end