function stage1_registry_verify_pkg(pkg, row)
%STAGE1_REGISTRY_VERIFY_PKG  Verify lattice against registry (v2 hex preferred).
v2calc = stage1_add_idx_hash_v2_hex(pkg);
v2row = '';
if isfield(row, 'add_idx_hash_v2')
    v2row = stage1_hash_field_to_char(row.add_idx_hash_v2);
end
if stage1_hash_v2_is_valid(v2row)
    if ~stage1_hash_hex_equal(v2calc, v2row)
        error('stage1:registryHashV2', ...
            'add_idx_hash_v2 mismatch: got %s registry %s (L=%d kappa=%g replica=%d)', ...
            v2calc, v2row, row.L, row.kappa, row.replica);
    end
    return;
end
if isfield(row, 'add_idx_hash') && stage1_add_idx_hash_is_legacy(row.add_idx_hash)
    return;
end
if isfield(row, 'add_idx_hash') && ~isempty(stage1_hash_field_to_char(row.add_idx_hash))
    c = stage1_add_idx_checksum(pkg);
    href = stage1_registry_parse_hash(row.add_idx_hash);
    if ~isequal(c, href)
        error('stage1:registryHash', ...
            'add_idx_hash mismatch: got %s, registry %s (L=%d kappa=%g replica=%d)', ...
            stage1_add_idx_checksum_str(c), stage1_add_idx_checksum_str(href), ...
            row.L, row.kappa, row.replica);
    end
end
end