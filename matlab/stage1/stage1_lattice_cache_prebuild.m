function stats = stage1_lattice_cache_prebuild(cache_dir, lat_rows)
%STAGE1_LATTICE_CACHE_PREBUILD  Build or verify all lattice caches (serial).
stats = struct('built', 0, 'skipped', 0, 'elapsed_s', 0);
if isempty(lat_rows)
    return;
end
t0 = tic;
if ~exist(cache_dir, 'dir')
    mkdir(cache_dir);
end
seen = containers.Map('KeyType', 'char', 'ValueType', 'logical');
for i = 1:numel(lat_rows)
    row = lat_rows(i);
    if numel(row) > 1
        row = row(1);
    end
    k = stage1_registry_row_key(row.L, row.kappa, row.replica);
    if isKey(seen, k)
        continue;
    end
    seen(k) = true;
    fpath = stage1_lattice_cache_path(cache_dir, row);
    if exist(fpath, 'file')
        try
            stage1_lattice_cache_load(cache_dir, row, 'verify_hash', true);
            stats.skipped = stats.skipped + 1;
            continue;
        catch
            if exist(fpath, 'file')
                delete(fpath);
            end
        end
    end
    fprintf('[lattice-cache] build L=%d k=%.3g rep=%d\n', row.L, row.kappa, row.replica);
    pkg = lattice_from_registry(row, 'verify_hash', true);
    stage1_lattice_cache_save(cache_dir, row, pkg);
    clear pkg;
    stats.built = stats.built + 1;
end
stats.elapsed_s = toc(t0);
stage1_log_flush('lattice cache prebuild: built %d skipped %d in %.1fs', ...
    stats.built, stats.skipped, stats.elapsed_s);
end