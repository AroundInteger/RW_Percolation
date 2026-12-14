function tf = stage1_use_parfor()
%STAGE1_USE_PARFOR  False under GNU Octave or without Parallel Computing Toolbox.
if stage1_is_octave()
    tf = false;
    return;
end
tf = true;
try
    if isempty(ver('parallel'))
        tf = false;
    end
catch
    tf = false;
end
end