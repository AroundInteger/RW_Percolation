function tf = stage1_is_octave()
%STAGE1_IS_OCTAVE  True when running under GNU Octave.
tf = (exist('OCTAVE_VERSION', 'builtin') == 5);
end