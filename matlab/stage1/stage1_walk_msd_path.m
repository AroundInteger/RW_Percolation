function fpath = stage1_walk_msd_path(msd_dir, L, kappa, replica, p)
name = sprintf('L%04d_k%03d_r%03d_p%s.mat', L, round(1000 * kappa), replica, ...
    strrep(sprintf('%.5f', p), '.', 'p'));
fpath = fullfile(msd_dir, name);
end