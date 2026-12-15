function sha = stage1_git_head()
%STAGE1_GIT_HEAD  Short commit hash (reads .git/HEAD — no subprocess).
%
%   Avoids macOS Xcode git shim blocking on licence prompts. Falls back to
%   'unknown' if .git is missing or unreadable.

sha = 'unknown';
here = fileparts(mfilename('fullpath'));
repo_root = fileparts(fileparts(here));
git_dir = stage1_git_dir(repo_root);
if isempty(git_dir)
    return;
end

head_path = fullfile(git_dir, 'HEAD');
if ~exist(head_path, 'file')
    return;
end

head_line = stage1_read_text_file(head_path);
if isempty(head_line)
    return;
end

full_sha = '';
if length(head_line) >= 5 && strcmp(head_line(1:4), 'ref:')
    ref = strtrim(head_line(5:end));
    full_sha = stage1_git_resolve_ref(git_dir, ref);
else
    full_sha = head_line;
end

full_sha = strtrim(full_sha);
if length(full_sha) < 7
    return;
end

sha = full_sha(1:7);
end