%RUN_OCTAVE_CI  Non-interactive Stage 1 smoke (GNU Octave or MATLAB).
setup_stage1_path();
if stage1_is_octave()
    fprintf('Runtime: Octave %s\n', OCTAVE_VERSION);
else
    fprintf('Runtime: MATLAB\n');
end
tic;
ok = stage1_validate('test');
t1 = toc;
fprintf('stage1_validate(test) in %.1fs -> %d\n', t1, ok);
if ~ok
    error('stage1_validate(test) failed');
end
tic;
stage1_rw3d_psp_equiv_test();
t1b = toc;
fprintf('stage1_rw3d_psp_equiv_test in %.1fs\n', t1b);
tic;
stage1_rw3d_chunk_tests();
t1c2 = toc;
fprintf('stage1_rw3d_chunk_tests in %.1fs\n', t1c2);
tic;
stage1_walk_ci_tests();
t1c = toc;
fprintf('stage1_walk_ci_tests in %.1fs\n', t1c);
here = fileparts(mfilename('fullpath'));
lat_reg = fullfile(here, 'output', 'ci_lattice_registry.csv');
walk_reg = fullfile(here, 'output', 'ci_walk_registry.csv');
if exist(lat_reg, 'file')
    delete(lat_reg);
end
tic;
stage1_geom_fss('test', 'registry_path', lat_reg, 'n_workers', 0);
t2 = toc;
fprintf('stage1_geom_fss(test) in %.1fs\n', t2);
tic;
stage1_walk_conv('test', 'lattice_registry', lat_reg, 'walk_registry', walk_reg, 'n_workers', 0);
t3 = toc;
fprintf('stage1_walk_conv(test) in %.1fs\n', t3);
tic;
stage1_run('test');
t4 = toc;
fprintf('stage1_run(test) in %.1fs\n', t4);
fprintf('TOTAL %.1fs\n', t1 + t1b + t1c2 + t1c + t2 + t3 + t4);