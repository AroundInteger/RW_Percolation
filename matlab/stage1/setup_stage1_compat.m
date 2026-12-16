function setup_stage1_compat()
%SETUP_STAGE1_COMPAT  GNU Octave shims (idempotent).
if ~stage1_is_octave()
    return;
end
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'octave_shims'));
end