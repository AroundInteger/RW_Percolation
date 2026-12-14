function ok = stage1_kappa_addidx_regression()
%STAGE1_KAPPA_ADDIDX_REGRESSION  Fixed build checksum after fenwick/swap-frontier optimisation.
% MATLAB (Threefry): REF_MATLAB. Octave (global rng fallback): REF_OCTAVE — different streams.

REF_MATLAB = 671365429797020;
REF_OCTAVE = 667603339574793;

if stage1_is_octave()
    REF = REF_OCTAVE;
else
    REF = REF_MATLAB;
end

pkg = kappa_lattice_pbc(20, 0.6, 42, stage1_build_p_cap(0.995));
c = stage1_add_idx_checksum(pkg);
ok = isequal(c, REF);
if ~ok
    tag = ternary(stage1_is_octave(), 'Octave', 'MATLAB');
    error('stage1:addidxRegression', ...
        'L=20 kappa=0.6 seed=42 (%s) checksum %.15g != REF %.15g', tag, c, REF);
end
end

function y = ternary(cond, a, b)
if cond
    y = a;
else
    y = b;
end
end