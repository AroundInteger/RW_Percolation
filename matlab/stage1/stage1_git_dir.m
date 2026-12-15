function git_dir = stage1_git_dir(repo_root)
%STAGE1_GIT_DIR  Resolve .git directory (supports gitfile worktrees).
git_dir = '';
if nargin < 1 || isempty(repo_root)
    here = fileparts(mfilename('fullpath'));
    repo_root = fileparts(fileparts(here));
end
dotgit = fullfile(repo_root, '.git');
if exist(dotgit, 'dir')
    git_dir = dotgit;
    return;
end
if exist(dotgit, 'file')
    txt = strtrim(stage1_read_text_file(dotgit));
    if length(txt) >= 7 && strcmp(txt(1:7), 'gitdir:')
        git_dir = strtrim(txt(8:end));
    end
end
end