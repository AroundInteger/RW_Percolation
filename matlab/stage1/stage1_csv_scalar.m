function s = stage1_csv_scalar(v)
%STAGE1_CSV_SCALAR  Format one cell for registry CSV export.
if islogical(v)
    v = double(v);
end
if isnumeric(v)
    s = num2str(v, '%.17g');
elseif ischar(v)
    s = v;
elseif isstring(v) && isscalar(v)
    s = char(v);
else
    s = char(string(v));
end
end