%RUN_OCTAVE_CI  Non-interactive Stage 1 smoke (GNU Octave or MATLAB).
setup_stage1_path();
fprintf('Runtime: %s\n', stage1_runtime_name());
tic;
ok = stage1_validate('test');
t1 = toc;
fprintf('stage1_validate(test) in %.1fs -> %d\n', t1, ok);
if ~ok
    error('stage1_validate(test) failed');
end
tic;
stage1_run('test');
t2 = toc;
fprintf('stage1_run(test) in %.1fs\n', t2);
fprintf('TOTAL %.1fs\n', t1 + t2);

function n = stage1_runtime_name()
if stage1_is_octave()
    n = sprintf('Octave %s', OCTAVE_VERSION);
else
    n = 'MATLAB';
end
end