function pkg = stage1_lattice_cache_load(cache_dir, row, varargin)
%STAGE1_LATTICE_CACHE_LOAD  Load cached pkg; verify add_idx_hash_v2 (hex).
defs = struct('verify_hash', true);
opts = stage1_parse_nv(varargin, defs);
fpath = stage1_lattice_cache_path(cache_dir, row);
if ~exist(fpath, 'file')
    error('stage1:latticeCache', 'Missing lattice cache: %s', fpath);
end
S = load(fpath, 'pkg');
pkg = S.pkg;
if opts.verify_hash
    stage1_lattice_cache_verify(pkg, row);
end
pkg.add_idx = int32(pkg.add_idx(:));
end

function stage1_lattice_cache_verify(pkg, row)
v2calc = stage1_add_idx_hash_v2_hex(pkg);
if isfield(pkg, 'add_idx_hash_v2') && ~isempty(pkg.add_idx_hash_v2)
    if ~stage1_hash_hex_equal(v2calc, pkg.add_idx_hash_v2)
        error('stage1:latticeCacheHash', ...
            'Cache add_idx_hash_v2 mismatch for L=%d k=%g rep=%d', row.L, row.kappa, row.replica);
    end
end
v2row = '';
if isfield(row, 'add_idx_hash_v2')
    v2row = stage1_hash_field_to_char(row.add_idx_hash_v2);
end
if ~stage1_hash_v2_is_valid(v2row)
    error('stage1:latticeCacheHash', ...
        ['Registry row L=%d k=%g rep=%d missing add_idx_hash_v2; ' ...
        'run lattice cache prebuild first.'], row.L, row.kappa, row.replica);
end
if ~stage1_hash_hex_equal(v2calc, v2row)
    error('stage1:latticeCacheHash', ...
        'Lattice cache v2 mismatch: got %s registry %s (L=%d k=%g rep=%d)', ...
        v2calc, v2row, row.L, row.kappa, row.replica);
end
end