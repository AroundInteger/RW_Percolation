function setup_stage1_path()
%SETUP_STAGE1_PATH  Add stage1 and parent matlab folders to the path.
here = fileparts(mfilename('fullpath'));
addpath(here);
addpath(fileparts(here));
setup_stage1_compat();
end