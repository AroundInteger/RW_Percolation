function sha = stage1_git_resolve_ref(git_dir, ref)
%STAGE1_GIT_RESOLVE_REF  Full hex SHA for refs/heads/... from files or packed-refs.
sha = '';
ref_file = fullfile(git_dir, ref);
if exist(ref_file, 'file')
    sha = stage1_read_text_file(ref_file);
    return;
end
packed = fullfile(git_dir, 'packed-refs');
if ~exist(packed, 'file')
    return;
end
fid = fopen(packed, 'r');
if fid < 0
    return;
end
c = onCleanup(@() fclose(fid));
line = fgetl(fid);
while ischar(line)
    line = strtrim(line);
    if isempty(line) || line(1) == '#'
        line = fgetl(fid);
        continue;
    end
    if line(1) == '^'
        line = fgetl(fid);
        continue;
    end
    parts = strsplit(line);
    if numel(parts) >= 2 && strcmp(parts{2}, ref)
        sha = parts{1};
        return;
    end
    line = fgetl(fid);
end
end