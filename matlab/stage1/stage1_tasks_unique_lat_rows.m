function rows = stage1_tasks_unique_lat_rows(tasks)
rows = struct([]);
if isempty(tasks)
    return;
end
seen = containers.Map('KeyType', 'char', 'ValueType', 'logical');
for i = 1:numel(tasks)
    r = tasks(i).lat_row;
    k = stage1_registry_row_key(r.L, r.kappa, r.replica);
    if isKey(seen, k)
        continue;
    end
    seen(k) = true;
  if isempty(rows)
        rows = r;
    else
        rows(end + 1) = r; %#ok<AGROW>
    end
end
end