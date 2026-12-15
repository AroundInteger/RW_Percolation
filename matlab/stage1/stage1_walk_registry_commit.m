function done = stage1_walk_registry_commit(result, filepath, cols, done)
%STAGE1_WALK_REGISTRY_COMMIT  Append registry row once (handles resume skips).
if isempty(result.row)
    return;
end
key = stage1_walk_registry_row_key(result.row.L, result.row.kappa, result.row.replica, ...
    result.row.p, result.row.NW, result.row.T_sim, ...
    [result.row.wait_mu, result.row.wait_sig], result.row.n_tsample, result.row.tag_mode);
if isKey(done, key)
    return;
end
stage1_walk_registry_append_one(filepath, result.row, cols);
done(key) = true;
end