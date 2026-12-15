function pkg = lattice_from_registry(row, varargin)
%LATTICE_FROM_REGISTRY  Rebuild lattice from a registry row; verify add_idx hash.
defs = struct('verify_hash', true, 'mat_dir', '', 'prefer_mat', true);
opts = stage1_parse_nv(varargin, defs);

row = normalize_row(row);
p_max = row.p_max;
if isnan(p_max) || isempty(p_max)
    p_max = 0.995;
end

if opts.prefer_mat && isfield(row, 'pkg_mat') && ~isempty(row.pkg_mat) && ~isempty(opts.mat_dir)
    fpath = fullfile(opts.mat_dir, char(row.pkg_mat));
    if exist(fpath, 'file')
        S = load(fpath, 'pkg');
        pkg = S.pkg;
        if opts.verify_hash
            stage1_registry_verify_hash(pkg, row);
        end
        return;
    end
end

[stream, ~] = stage1_rand_stream(row.seed);
pkg = kappa_lattice_pbc(row.L, row.kappa, row.seed, p_max, stream);
if opts.verify_hash
    stage1_registry_verify_hash(pkg, row);
end
end

function stage1_registry_verify_hash(pkg, row)
c = stage1_add_idx_checksum(pkg);
href = uint64(int64(round(double(row.add_idx_hash))));
if ~isequal(c, href)
    error('stage1:registryHash', ...
        'add_idx_hash mismatch: got %s, registry %s (L=%d kappa=%g replica=%d)', ...
        stage1_add_idx_checksum_str(c), stage1_add_idx_checksum_str(href), ...
        row.L, row.kappa, row.replica);
end
end

function row = normalize_row(row)
if exist('istable', 'builtin') && istable(row)
    row = table2struct(row);
end
if numel(row) > 1
    error('Pass a single registry row');
end
end