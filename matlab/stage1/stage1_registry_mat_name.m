function fname = stage1_registry_mat_name(L, kappa, replica)
fname = sprintf('L%04d_k%03d_r%03d.mat', L, round(1000 * kappa), replica);
end