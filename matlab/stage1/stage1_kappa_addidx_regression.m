function ok = stage1_kappa_addidx_regression()
%STAGE1_KAPPA_ADDIDX_REGRESSION  Fixed build checksum after fenwick/swap-frontier optimisation.
% Recorded on branch cursor/stage1-pipeline-ba20 (fenwick void + swap frontier).
% Checksum uses stage1_rand_stream (Octave: rng; MATLAB: Threefry). Re-record after
% changing RNG type. Frontier order differs from pre-5e8b627 list-scan builds.
REF = 667603339574793;
pkg = kappa_lattice_pbc(20, 0.6, 42, stage1_build_p_cap(0.995));
c = stage1_add_idx_checksum(pkg);
ok = isequal(c, REF);
if ~ok
    error('stage1:addidxRegression', 'L=20 kappa=0.6 seed=42 checksum %.15g != REF %.15g', c, REF);
end
end