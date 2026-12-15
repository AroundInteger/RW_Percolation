function cols = stage1_walk_registry_columns(LW_list)
cols = {'L', 'kappa', 'replica', 'p', 'seed', 'git_commit', 'pc_geom_void', ...
    'nfree_frac', 'nw_used', 'T_sim', 'msd_mat'};
for lw = LW_list(:)'
    cols{end + 1} = sprintf('alpha_LW%d', lw); %#ok<AGROW>
    cols{end + 1} = sprintf('r2_LW%d', lw);
end
end