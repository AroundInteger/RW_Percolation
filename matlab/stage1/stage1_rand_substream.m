function sj = stage1_rand_substream(stream, index)
if isempty(stream)
    sj = [];
    return;
end
if stage1_is_octave()
    sj = [];
    rng(mod(index * 10007, 2^31 - 1));
else
    sj = stream;
    sj.Substream = index;
end
end