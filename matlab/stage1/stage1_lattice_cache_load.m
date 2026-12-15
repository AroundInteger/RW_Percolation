function pkg = stage1_lattice_cache_load(cache_dir, row, varargin)
%STAGE1_LATTICE_CACHE_LOAD  Load cached pkg; verify registry add_idx_hash.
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
if isfield(pkg, 'add_idx_hash') && ~isempty(pkg.add_idx_hash)
    href = stage1_registry_parse_hash(row.add_idx_hash);
    got = stage1_registry_parse_hash(pkg.add_idx_hash);
    if ~isequal(got, href)
        error('stage1:latticeCacheHash', 'Cached add_idx_hash mismatch for L=%d k=%g rep=%d', ...
            row.L, row.kappa, row.replica);
    end
end
c = stage1_add_idx_checksum(pkg);
href = stage1_registry_parse_hash(row.add_idx_hash);
if ~isequal(c, href)
    error('stage1:latticeCacheHash', ...
        'Lattice cache checksum mismatch: got %s registry %s', ...
        stage1_add_idx_checksum_str(c), stage1_add_idx_checksum_str(href));
end
end