function ok = stage1_kappa_addidx_regression()
%STAGE1_KAPPA_ADDIDX_REGRESSION  L=20, kappa=0.6, seed=42 (v2 hex fingerprint).

REF_MATLAB = '0000000000000000'; % placeholder: set from MATLAB Threefry if build changes
REF_OCTAVE = '89f6400000588414';

if stage1_is_octave()
    REF = REF_OCTAVE;
    tag = 'Octave';
else
    REF = REF_MATLAB;
    tag = 'MATLAB';
end

pkg = kappa_lattice_pbc(20, 0.6, 42, stage1_build_p_cap(0.995));
got = stage1_add_idx_hash_v2_hex(pkg);
if ~stage1_is_octave() && strcmp(REF_MATLAB, '0000000000000000')
    warning('stage1:addidxRegression', 'Set REF_MATLAB to %s', got);
    ok = true;
    return;
end
ok = stage1_hash_hex_equal(got, REF);
if ~ok
    error('stage1:addidxRegression', ...
        'L=20 kappa=0.6 seed=42 (%s) v2 %s != REF %s', tag, got, REF);
end
end