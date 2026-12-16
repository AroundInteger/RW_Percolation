function [stream, rng_type] = stage1_rand_stream(seed)
%STAGE1_RAND_STREAM  Per-lattice RandStream (parfor-safe); Octave uses rng().
%
%   MATLAB: prefer Threefry, fallback mrg32k3a. Seed is reduced mod 2^32-1.
%   Octave: no RandStream — legacy global rng(seed) (stream returned empty).

seed32 = mod(double(seed), 2^32 - 1);
if seed32 < 1
    seed32 = 1;
end

if stage1_is_octave()
    rng(seed32);
    stream = [];
    rng_type = 'octave_rng';
    return;
end

stream = [];
rng_type = '';
try
    stream = RandStream('Threefry', 'Seed', seed32);
    rng_type = 'Threefry';
catch
    try
        stream = RandStream('mrg32k3a', 'Seed', seed32);
        rng_type = 'mrg32k3a';
    catch ME
        error('stage1:rng', 'No supported RandStream: %s', ME.message);
    end
end
end