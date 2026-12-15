function fpath = stage1_lattice_cache_save(cache_dir, row, pkg)
%STAGE1_LATTICE_CACHE_SAVE  Write minimal lattice package (atomic).
if ~exist(cache_dir, 'dir')
    mkdir(cache_dir);
end
pkg = stage1_lattice_pkg_strip(pkg);
href = stage1_add_idx_checksum(pkg);
pkg.add_idx_hash = stage1_add_idx_checksum_str(href);
fpath = stage1_lattice_cache_path(cache_dir, row);
nbytes = numel(pkg.add_idx) * 4 + 4096;
fmt = '-v7';
if nbytes > 1.9e9
    fmt = '-v7.3';
end
stage1_atomic_save_mat(fpath, struct('pkg', pkg), fmt);
end