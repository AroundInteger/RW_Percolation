function sha = stage1_git_head()
%STAGE1_GIT_HEAD  Short commit hash for registry provenance.
here = fileparts(mfilename('fullpath'));
repo_root = fileparts(fileparts(here));
cmd = sprintf('git -C %s rev-parse --short HEAD 2>/dev/null', repo_root);
[st, out] = system(cmd);
if st ~= 0
    sha = 'unknown';
else
    sha = strtrim(out);
end
end