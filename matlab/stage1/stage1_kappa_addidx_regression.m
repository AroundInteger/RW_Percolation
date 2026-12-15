function ok = stage1_kappa_addidx_regression()
%STAGE1_KAPPA_ADDIDX_REGRESSION  L=20, kappa=0.6, seed=42 (uint64 checksum).

REF_MATLAB = uint64(671365429797020); % Threefry (MATLAB R2026b)
REF_OCTAVE = uint64(667603339574793); % global rng fallback

if stage1_is_octave()
    REF = REF_OCTAVE;
    tag = 'Octave';
else
    REF = REF_MATLAB;
    tag = 'MATLAB';
end

pkg = kappa_lattice_pbc(20, 0.6, 42, stage1_build_p_cap(0.995));
c = stage1_add_idx_checksum(pkg);
ok = isequal(c, REF);
if ~ok
    error('stage1:addidxRegression', ...
        'L=20 kappa=0.6 seed=42 (%s) checksum %s != REF %s', ...
        tag, stage1_add_idx_checksum_str(c), stage1_add_idx_checksum_str(REF));
end
end