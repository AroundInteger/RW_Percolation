function [stats, lat_rows] = stage1_lattice_cache_prebuild(cache_dir, lat_rows, registry_path)
%STAGE1_LATTICE_CACHE_PREBUILD  Build/upgrade caches; patch registry add_idx_hash_v2.
if nargin < 3
    registry_path = '';
end
stats = struct('built', 0, 'skipped', 0, 'upgraded', 0, 'elapsed_s', 0);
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
            row_chk = stage1_lat_row_ensure_v2(row, registry_path, fpath);
            stage1_lattice_cache_load(cache_dir, row_chk, 'verify_hash', true);
            lat_rows = stage1_lat_rows_set_v2(lat_rows, row_chk, row_chk.add_idx_hash_v2);
            stats.skipped = stats.skipped + 1;
            continue;
        catch ME
            if exist(fpath, 'file') && stage1_lattice_cache_try_upgrade(fpath, row, registry_path)
                stats.upgraded = stats.upgraded + 1;
                lat_rows = stage1_lat_rows_set_v2(lat_rows, row, row.add_idx_hash_v2);
                continue;
            end
            if exist(fpath, 'file')
                delete(fpath);
            end
            if ~isempty(ME.identifier)
                stage1_log_flush('lattice cache rebuild: %s', ME.message);
            end
        end
    end
    fprintf('[lattice-cache] build L=%d k=%.3g rep=%d\n', row.L, row.kappa, row.replica);
    pkg = lattice_from_registry(row, 'verify_hash', true);
    v2 = stage1_add_idx_hash_v2_hex(pkg);
    row.add_idx_hash_v2 = v2;
    lat_rows = stage1_lat_rows_set_v2(lat_rows, row, v2);
    if ~isempty(registry_path)
        stage1_registry_patch_v2(registry_path, row.L, row.kappa, row.replica, v2);
    end
    stage1_lattice_cache_save(cache_dir, row, pkg);
    clear pkg;
    stats.built = stats.built + 1;
end
stats.elapsed_s = toc(t0);
stage1_log_flush('lattice cache prebuild: built %d upgraded %d skipped %d in %.1fs', ...
    stats.built, stats.upgraded, stats.skipped, stats.elapsed_s);
end

function ok = stage1_lattice_cache_try_upgrade(fpath, row, registry_path)
ok = false;
try
    S = load(fpath, 'pkg');
    pkg = S.pkg;
    v2 = stage1_add_idx_hash_v2_hex(pkg);
    row.add_idx_hash_v2 = v2;
    if ~isempty(registry_path)
        stage1_registry_patch_v2(registry_path, row.L, row.kappa, row.replica, v2);
    end
    row_chk = row;
    row_chk.add_idx_hash_v2 = v2;
    pkg.add_idx_hash_v2 = v2;
    stage1_lattice_cache_verify(pkg, row_chk);
    cache_dir = fileparts(fpath);
    stage1_lattice_cache_save(cache_dir, row, pkg);
    ok = true;
catch
    ok = false;
end
end

function row = stage1_lat_row_ensure_v2(row, registry_path, fpath)
v2row = '';
if isfield(row, 'add_idx_hash_v2')
    v2row = stage1_hash_field_to_char(row.add_idx_hash_v2);
end
if stage1_hash_v2_is_valid(v2row)
    row.add_idx_hash_v2 = v2row;
    return;
end
S = load(fpath, 'pkg');
if isfield(S.pkg, 'add_idx_hash_v2') && ~isempty(S.pkg.add_idx_hash_v2)
    v2 = stage1_hash_field_to_char(S.pkg.add_idx_hash_v2);
else
    v2 = stage1_add_idx_hash_v2_hex(S.pkg);
end
row.add_idx_hash_v2 = v2;
if ~isempty(registry_path)
    stage1_registry_patch_v2(registry_path, row.L, row.kappa, row.replica, v2);
end
end

function lat_rows = stage1_lat_rows_set_v2(lat_rows, row, v2)
for j = 1:numel(lat_rows)
    if lat_rows(j).L == row.L && abs(lat_rows(j).kappa - row.kappa) < 1e-9 && ...
            lat_rows(j).replica == row.replica
        lat_rows(j).add_idx_hash_v2 = v2;
    end
end
end