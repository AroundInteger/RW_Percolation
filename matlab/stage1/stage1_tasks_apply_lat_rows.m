function tasks = stage1_tasks_apply_lat_rows(tasks, lat_rows)
%STAGE1_TASKS_APPLY_LAT_ROWS  Copy add_idx_hash_v2 onto task lat_row structs.
if isempty(tasks) || isempty(lat_rows)
    return;
end
by_key = containers.Map('KeyType', 'char', 'ValueType', 'any');
for i = 1:numel(lat_rows)
    r = lat_rows(i);
    k = stage1_registry_row_key(r.L, r.kappa, r.replica);
    by_key(k) = r;
end
for i = 1:numel(tasks)
    r = tasks(i).lat_row;
    k = stage1_registry_row_key(r.L, r.kappa, r.replica);
    if isKey(by_key, k)
        u = by_key(k);
        if isfield(u, 'add_idx_hash_v2') && ~isempty(u.add_idx_hash_v2)
            tasks(i).lat_row.add_idx_hash_v2 = u.add_idx_hash_v2;
        end
    end
end
end