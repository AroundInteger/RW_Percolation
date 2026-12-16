function stage1_atomic_save_mat(filepath, S, varargin)
%STAGE1_ATOMIC_SAVE_MAT  Save struct fields atomically (temp then rename).
if ~isstruct(S) || isempty(fieldnames(S))
    error('stage1:atomicSave', 'S must be a non-empty struct');
end
[d, b, ~] = fileparts(filepath);
if isempty(d)
    d = pwd;
end
if ~exist(d, 'dir')
    mkdir(d);
end
part = fullfile(d, ['.', b, '_', sprintf('%d', round(1e3 * mod(now, 1))), '.part']);
if exist(part, 'file')
    delete(part);
end
names = fieldnames(S);
fmt = '';
if ~isempty(varargin) && strncmp(char(varargin{1}), '-v', 2)
    fmt = char(varargin{1});
end
for i = 1:numel(names)
    eval(sprintf('%s = S.%s;', names{i}, names{i}));
end
if stage1_is_octave()
    save(part, names{:});
elseif isempty(fmt)
    save(part, '-struct', 'S', names{:});
else
    save(part, fmt, '-struct', 'S', names{:});
end
if exist(filepath, 'file')
    delete(filepath);
end
[ok, msg] = movefile(part, filepath);
if ~ok
    error('stage1:atomicSave', 'movefile failed: %s', msg);
end
end