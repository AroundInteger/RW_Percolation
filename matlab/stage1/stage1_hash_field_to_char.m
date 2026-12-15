function s = stage1_hash_field_to_char(v)
%STAGE1_HASH_FIELD_TO_CHAR  Normalise registry hash column to char (exact).
if ischar(v)
    s = strtrim(v);
    return;
end
if isstring(v) && isscalar(v)
    s = strtrim(char(v));
    return;
end
if isnumeric(v) && ~isempty(v)
    x = double(v(1));
    if isnan(x)
        s = '';
        return;
    end
    if x >= 9e18
        s = '9223372036854775807';
        return;
    end
    if abs(x) <= 9007199254740992
        s = sprintf('%.0f', x);
        return;
    end
    s = '9223372036854775807';
    return;
end
s = '';
end