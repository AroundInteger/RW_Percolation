function pool = stage1_geom_fss_pool(n_workers)
%STAGE1_GEOM_FSS_POOL  Open or resize a parallel pool when requested.
pool = [];
if nargin < 1 || isempty(n_workers) || n_workers < 1
    return;
end
if stage1_is_octave() || ~stage1_use_parfor()
    return;
end
pool = gcp('nocreate');
if isempty(pool)
    pool = parpool('Processes', n_workers);
    return;
end
if pool.NumWorkers ~= n_workers
    delete(pool);
    pool = parpool('Processes', n_workers);
end
end