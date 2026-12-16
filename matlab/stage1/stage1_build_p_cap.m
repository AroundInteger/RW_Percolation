function p_cap = stage1_build_p_cap(p_max)
%STAGE1_BUILD_P_CAP  Fixed build cap so add_idx prefixes do not depend on requested p_max.
%   Growth RNG / permutation is always drawn to this cap; p_max only selects use.
p_cap = min(0.9995, max(p_max, 0.995));
end