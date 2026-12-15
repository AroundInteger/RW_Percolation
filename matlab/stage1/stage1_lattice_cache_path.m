function fpath = stage1_lattice_cache_path(cache_dir, row)
%STAGE1_LATTICE_CACHE_PATH  Filesystem path for a registry lattice key.
key = stage1_registry_row_key(row.L, row.kappa, row.replica);
name = strrep(strrep(key, '|', '_'), '.', 'p');
fpath = fullfile(cache_dir, [name, '.mat']);
end