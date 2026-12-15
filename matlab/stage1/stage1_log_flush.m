function stage1_log_flush(fmt, varargin)
%STAGE1_LOG_FLUSH  Timestamped line for -batch logs (fprintf + drawnow).
ts = datestr(now, 'yyyy-mm-dd HH:MM:SS');
fprintf('[%s] ', ts);
fprintf(fmt, varargin{:});
fprintf('\n');
if stage1_is_octave()
    fflush(stdout);
else
    drawnow('nocallback');
end
end